//
//  PhoneCommunicator.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 24.05.2023.
//

import Foundation
import WatchConnectivity
import OSLog
import Combine

// MARK: - Protocol
protocol PhoneCommunicatorProtocol {
    var templatesPublisher: AnyPublisher<[Workout], Never> { get }
    /// What was logged the last time each exercise was done, once the iPhone has sent it.
    var lastTimeSetsPublisher: AnyPublisher<LastTimeSets, Never> { get }
    /// The latest streak's workouts, or `nil` until the iPhone has sent them.
    var trainingHistoryPublisher: AnyPublisher<TrainingHistory?, Never> { get }
    /// The workout that the iPhone wants started here, or `nil` when it doesn't wait for one.
    var startRequestPublisher: AnyPublisher<WorkoutStartRequest?, Never> { get }
    func requestWorkoutTemplates() async throws -> [Workout]
    func send(workoutSession: WorkoutSession)
    /// The workout that started then is over, saved or discarded.
    func sendWorkoutEnded(startedAt startDate: Date)
    /// Only gets there while the iPhone is near.
    func send(_ refusal: WorkoutStartRefusal)
}

// MARK: - PhoneCommunicator
class PhoneCommunicator: NSObject, WCSessionDelegate, PhoneCommunicatorProtocol {

    // MARK: - Properties
    var templatesPublisher: AnyPublisher<[Workout], Never> {
        templatesSubject.eraseToAnyPublisher()
    }

    var lastTimeSetsPublisher: AnyPublisher<LastTimeSets, Never> {
        lastTimeSetsSubject.eraseToAnyPublisher()
    }

    var trainingHistoryPublisher: AnyPublisher<TrainingHistory?, Never> {
        trainingHistorySubject.eraseToAnyPublisher()
    }

    var startRequestPublisher: AnyPublisher<WorkoutStartRequest?, Never> {
        startRequestSubject.eraseToAnyPublisher()
    }

    private let templatesSubject = CurrentValueSubject<[Workout], Never>([])
    private let startRequestSubject = CurrentValueSubject<WorkoutStartRequest?, Never>(nil)
    private let lastTimeSetsSubject = CurrentValueSubject<LastTimeSets, Never>(.empty)
    private let trainingHistorySubject = CurrentValueSubject<TrainingHistory?, Never>(nil)
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: PhoneCommunicator.self)
    )
    private let session = WCSession.default

    // MARK: - Initializers
    override init() {
        super.init()

        configure()
    }
    
    // MARK: - Public Methods
    func send(workoutSession: WorkoutSession) {
        do {
            let userInfo = try WatchMessage.workoutSession(workoutSession).toDictionary()
            session.transferUserInfo(userInfo)
            logger.info("Queued workout session for transfer via transferUserInfo")
        } catch {
            logger.error("Failed to encode workout session for transfer: \(error.localizedDescription)")
        }
    }

    func sendWorkoutEnded(startedAt startDate: Date) {
        do {
            session.transferUserInfo(try WatchMessage.workoutEnded(startDate: startDate).toDictionary())
        } catch {
            logger.error("Failed to encode that the workout ended: \(error.localizedDescription)")
        }
    }

    func send(_ refusal: WorkoutStartRefusal) {
        do {
            let data = try WatchMessage.startRefused(refusal).toData()
            session.sendMessageData(data, replyHandler: { _ in }, errorHandler: { [weak self] error in
                self?.logger.error("Couldn't tell the iPhone why nothing started: \(error.localizedDescription)")
            })
        } catch {
            logger.error("Failed to encode why nothing started: \(error.localizedDescription)")
        }
    }

    func requestWorkoutTemplates() async throws -> [Workout] {
        let requestData = try WatchMessage.requestTemplates.toData()

        logger.info("Requesting workout templates")

        guard session.isReachable else {
            logger.info("Phone not reachable, falling back to cached application context")
            return templatesFromCachedContext()
        }

        return try await withCheckedThrowingContinuation { continuation in
            session.sendMessageData(requestData, replyHandler: { [weak self] response in
                guard let self else { return }
                self.logger.debug("Decoding workout templates from reply")
                do {
                    let templates = try WatchPayload.decode([Workout].self, from: response)
                    continuation.resume(returning: templates)
                } catch {
                    self.logger.error("Error decoding templates: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                }
            }, errorHandler: { [weak self] error in
                guard let self else { return }
                self.logger.error("sendMessageData failed: \(error.localizedDescription), falling back to cached context")
                let cached = self.templatesFromCachedContext()
                continuation.resume(returning: cached)
            })
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        logger.info("Session activated with state \(activationState.rawValue)")
        if activationState == .activated {
            guard let cached = cachedContext() else { return }
            if !cached.workouts.isEmpty {
                logger.info("Found \(cached.workouts.count) templates in cached application context on activation")
                templatesSubject.send(cached.workouts)
            }
            publishExtras(of: cached)
        }
    }

    func session(_ session: WCSession, didFinish userInfoTransfer: WCSessionUserInfoTransfer, error: Error?) {
        // Transfers wait in the system queue until the phone is available, so an error here
        // is a permanent failure rather than a connectivity blip; surface it in the logs.
        if let error {
            logger.error("Workout session transfer failed: \(error.localizedDescription)")
        } else {
            logger.info("Workout session transfer delivered to phone")
        }
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        logger.info("Received application context from phone")
        do {
            let context = try WatchContext(dictionary: applicationContext)
            logger.info("Decoded \(context.workouts.count) templates from application context")
            templatesSubject.send(context.workouts)
            publishExtras(of: context)
        } catch {
            logger.error("Failed to decode application context: \(error.localizedDescription)")
        }
    }

    // MARK: - Private Methods
    private func configure() {
        guard WCSession.isSupported() else {
            logger.info("WCSession is not support on watch!")
            return
        }
        logger.info("WCSession is supported on watch")
        session.delegate = self
        session.activate()
    }
    
    /// Except for the start, keeps what's already known when the iPhone sent the workouts without the rest.
    private func publishExtras(of context: WatchContext) {
        if let lastTimeSets = context.lastTimeSets {
            lastTimeSetsSubject.send(lastTimeSets)
        }
        if let trainingHistory = context.trainingHistory {
            trainingHistorySubject.send(trainingHistory)
        }
        startRequestSubject.send(context.startRequest)
    }

    private func templatesFromCachedContext() -> [Workout] {
        cachedContext()?.workouts ?? []
    }

    private func cachedContext() -> WatchContext? {
        let context = session.receivedApplicationContext
        guard !context.isEmpty else { return nil }

        do {
            return try WatchContext(dictionary: context)
        } catch {
            logger.error("Failed to decode cached application context: \(error.localizedDescription)")
            return nil
        }
    }
}

// MARK: - MockedPhoneCommunicator
class MockedPhoneCommunicator: PhoneCommunicatorProtocol {

    private let templatesSubject = CurrentValueSubject<[Workout], Never>([])

    var templatesPublisher: AnyPublisher<[Workout], Never> {
        templatesSubject.eraseToAnyPublisher()
    }

    /// The squats and the bench press of the mocked workouts, both done before.
    var lastTimeSetsPublisher: AnyPublisher<LastTimeSets, Never> {
        Just(
            LastTimeSets([
                Exercise.mockedBBSquats.key: [LastTimeSet(reps: 6, weight: 80), LastTimeSet(reps: 5, weight: 82.5)],
                Exercise.mockedBBBenchPress.key: [LastTimeSet(reps: 18, weight: 60)]
            ])
        )
        .eraseToAnyPublisher()
    }

    /// A 12-day streak, trained every other day until yesterday.
    var trainingHistoryPublisher: AnyPublisher<TrainingHistory?, Never> {
        let dates = [12, 10, 8, 6, 4, 2, 1].map { Date.now.addingTimeInterval(-86_400 * $0) }
        return Just(TrainingHistory(workoutDates: dates, workoutCount: 48)).eraseToAnyPublisher()
    }

    var startRequestPublisher: AnyPublisher<WorkoutStartRequest?, Never> {
        Just(nil).eraseToAnyPublisher()
    }

    func requestWorkoutTemplates() async throws -> [Workout] {
        [.mockedWorkoutTemplate, .mockedWorkoutTemplate2()]
    }

    func send(workoutSession: WorkoutSession) {}

    func sendWorkoutEnded(startedAt startDate: Date) {}

    func send(_ refusal: WorkoutStartRefusal) {}
}
