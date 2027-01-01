//
//  WatchCommunicator.swift
//  WorkoutApp
//
//  Created by Raul Pele on 24.05.2023.
//

import Foundation
import WatchConnectivity
import OSLog
import Combine

// MARK: - Protocol
protocol WatchCommunicatorProtocol: AnyObject {
    /// Whether there's a paired Watch with the app on it, near or not.
    var isWatchAppInstalled: Bool { get }
    /// The Watch can't start the workout it was asked to.
    var startRefusalPublisher: AnyPublisher<WorkoutStartRefusal, Never> { get }
    /// The workout for the Watch to start. Set it to `nil` once nothing waits for that, so a Watch that comes back
    /// later doesn't find it.
    func setStartRequest(_ request: WorkoutStartRequest?)
}

// MARK: - WatchCommunicator
class WatchCommunicator: NSObject, WCSessionDelegate, WatchCommunicatorProtocol {

    // MARK: - Properties
    var isWatchAppInstalled: Bool {
        session.activationState == .activated && session.isPaired && session.isWatchAppInstalled
    }

    var startRefusalPublisher: AnyPublisher<WorkoutStartRefusal, Never> {
        startRefusals.eraseToAnyPublisher()
    }

    private let workoutRepository: any WorkoutRepository
    private let statsService: any WorkoutStatsServiceProtocol
    private let sessionInbox: WorkoutSessionInbox
    private let onWorkoutEnded: @MainActor (_ startDate: Date) -> Void

    private let session = WCSession.default

    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: WatchCommunicator.self)
    )

    /// Sends when the watch may have missed what was sent before: after activating, which can be for another
    /// watch, once the watch app is installed, and when it asks for the workouts.
    private let resends = PassthroughSubject<Void, Never>()
    private let startRequests = CurrentValueSubject<WorkoutStartRequest?, Never>(nil)
    private let startRefusals = PassthroughSubject<WorkoutStartRefusal, Never>()
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initializers
    init(workoutRepository: any WorkoutRepository,
         statsService: any WorkoutStatsServiceProtocol,
         sessionInbox: WorkoutSessionInbox,
         onWorkoutEnded: @escaping @MainActor (_ startDate: Date) -> Void = { _ in }) {
        self.workoutRepository = workoutRepository
        self.statsService = statsService
        self.sessionInbox = sessionInbox
        self.onWorkoutEnded = onWorkoutEnded
        super.init()
        subscribeToChanges()
        configure()
    }

    // MARK: - Public Methods
    func setStartRequest(_ request: WorkoutStartRequest?) {
        startRequests.send(request)
    }

    // MARK: - Private Methods

    private func configure() {
        guard WCSession.isSupported() else {
            logger.info("Session is not supported on phone.")
            return
        }

        logger.info("Session is supported on phone.")
        session.delegate = self
        session.activate()
    }

    /// Mirrors every change of the templates and the history into the application context.
    ///
    /// Subscribed once, here rather than on activation, so re-activating after a watch
    /// switch doesn't stack subscriptions. `dropFirst()` skips the repository's initial
    /// placeholder (`[]` before anything has loaded), which would otherwise replace the
    /// watch's cached list with nothing; activation triggers a real load instead.
    ///
    /// The templates don't wait for the history: until it has loaded, they go without it. Reloading the same
    /// data sends nothing, except when the watch may have missed it.
    private func subscribeToChanges() {
        workoutRepository
            .entitiesPublisher
            .dropFirst()
            .combineLatest(statsService.statsPublisher.map(Optional.some).prepend(nil))
            .map { workouts, stats in
                (workouts, stats?.lastTimeSetsOfAllExercises(), stats?.latestTrainingHistory())
            }
            .combineLatest(startRequests)
            .map { data, startRequest in
                let (workouts, lastTimeSets, trainingHistory) = data
                return WatchContext(
                    workouts: workouts,
                    lastTimeSets: lastTimeSets,
                    trainingHistory: trainingHistory,
                    startRequest: startRequest
                )
            }
            .removeDuplicates()
            .combineLatest(resends.prepend(()))
            .sink { [weak self] context, _ in
                self?.updateApplicationContext(with: context)
            }
            .store(in: &cancellables)
    }

    private func updateApplicationContext(with context: WatchContext) {
        guard session.activationState == .activated else {
            logger.debug("Session not activated yet, skipping application context update")
            return
        }

        do {
            try session.updateApplicationContext(context.toDictionary())
            logger.info("Updated application context with \(context.workouts.count) workout templates")
        } catch {
            logger.error("Failed to update application context: \(error.localizedDescription)")
        }
    }

    /// Loads the history and the templates from storage; the subscription pushes the result to the watch.
    private func reloadContext() async {
        do {
            try await statsService.loadData()
        } catch {
            logger.error("Failed to load the history for the watch: \(error.localizedDescription)")
        }
        do {
            try await workoutRepository.loadData()
        } catch {
            logger.error("Failed to load workout templates for the watch: \(error.localizedDescription)")
        }
    }

    /// Last resort when a session can't be written to the inbox: save it straight away.
    private func saveDirectly(_ workoutSession: WorkoutSession) async {
        do {
            try await sessionInbox.saveDirectly(workoutSession)
            logger.info("Saved workout session \(workoutSession.id) directly")
        } catch {
            logger.error("Failed to save workout session \(workoutSession.id): \(error.localizedDescription)")
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error {
            logger.error("Session activation failed: \(error.localizedDescription)")
        }
        logger.info("Session activation complete with state: \(activationState.rawValue)")
        guard activationState == .activated else { return }

        resends.send()
        // Push the real template list to the (possibly newly paired) watch.
        Task { await reloadContext() }
        // Retry sessions an earlier launch received but couldn't save.
        Task { await sessionInbox.drain() }
    }

    /// The watch was paired or unpaired, or its app was installed or removed.
    func sessionWatchStateDidChange(_ session: WCSession) {
        guard session.activationState == .activated, session.isWatchAppInstalled else { return }
        logger.info("The watch app is installed, sending it the latest context")
        resends.send()
    }

    func sessionDidBecomeInactive(_ session: WCSession) {
        logger.info("Session did become inactive.")
    }

    func sessionDidDeactivate(_ session: WCSession) {
        // The user switched to another Apple Watch. The session must be activated again to
        // connect to it; activation then re-pushes the templates.
        logger.info("Session did deactivate, reactivating for the newly active watch")
        session.activate()
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        logger.info("Received user info from watch")

        let workoutSession: WorkoutSession
        do {
            switch try WatchMessage.fromDictionary(userInfo) {
            case .workoutSession(let received):
                workoutSession = received
            case .workoutEnded(let startDate):
                let onWorkoutEnded = onWorkoutEnded
                Task { @MainActor in onWorkoutEnded(startDate) }
                return
            case .requestTemplates, .workoutTemplates, .startRefused:
                return
            }
        } catch {
            logger.error("Failed to decode user info: \(error.localizedDescription)")
            return
        }
        logger.info("Received workout session from Watch: \(workoutSession.id)")

        // WatchConnectivity considers the transfer delivered once this method returns, so
        // persist it before returning and save from disk.
        do {
            try sessionInbox.store(workoutSession)
        } catch {
            logger.error("Failed to persist workout session \(workoutSession.id) to the inbox: \(error.localizedDescription)")
            Task { await saveDirectly(workoutSession) }
            return
        }
        Task { await sessionInbox.drain() }
    }

    func session(_ session: WCSession, didReceiveMessageData messageData: Data, replyHandler: @escaping (Data) -> Void) {
        Task {
            var replyData: Data = .init()
            do {
                let message = try WatchMessage.fromData(messageData)
                switch message {
                case .requestTemplates:
                    logger.info("Received request for workout templates from Watch")

                    do {
                        try await workoutRepository.loadData()
                    } catch {
                        logger.error("Failed to load workout data: \(error.localizedDescription)")
                    }
                    resends.send() // the reply only has the workouts

                    let workouts = await withCheckedContinuation { continuation in
                        var cancellable: AnyCancellable?
                        cancellable = workoutRepository.entitiesPublisher
                            .first()
                            .sink { workouts in
                                continuation.resume(returning: workouts)
                                cancellable?.cancel()
                            }
                    }

                    logger.info("Sending \(workouts.count) workout templates to Watch")
                    replyData = try WatchPayload.encode(workouts)

                case .startRefused(let refusal):
                    logger.info("The Watch can't start the workout: \(refusal.reason.rawValue)")
                    startRefusals.send(refusal)

                default:
                    break
                }
            } catch {
                logger.error("Error in watch communicator while reading templates: \(error.localizedDescription)")
            }
            replyHandler(replyData)
        }
    }
}

// MARK: - MockedWatchCommunicator
class MockedWatchCommunicator: WatchCommunicatorProtocol {
    let isWatchAppInstalled = false

    var startRefusalPublisher: AnyPublisher<WorkoutStartRefusal, Never> {
        Empty().eraseToAnyPublisher()
    }

    func setStartRequest(_ request: WorkoutStartRequest?) {}
}
