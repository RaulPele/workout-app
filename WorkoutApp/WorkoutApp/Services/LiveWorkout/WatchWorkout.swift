//
//  WatchWorkout.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation
import HealthKit
import Observation

// MARK: - WatchWorkout
/// The workout that's running on the Watch, as it last said. This iPhone shows it, and asks the Watch for what the
/// user does here. Only what the Watch says back changes it.
///
/// Nothing here is ever saved: the finished workout comes from the Watch as a session of its own, through
/// `WatchCommunicator`.
@MainActor
@Observable
final class WatchWorkout: NSObject {

    // MARK: - Properties
    private(set) var lifecycle: WorkoutLifecycle = .idle
    /// Kept until `dismissSummary()` once the workout is over, so the screen doesn't empty while it closes.
    private(set) var update: LiveWorkoutUpdate?
    private(set) var watchRequest: WatchRequestState?
    private var isConnected = false
    /// The latest of this iPhone's starts that it gave up on.
    @ObservationIgnored private(set) var withdrawnStartIDs: [WorkoutStartRequest.ID] = []

    @ObservationIgnored private let healthStore = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    /// When the last workout known to be over started. Updates of it that come in late are ignored.
    @ObservationIgnored private var endedStartDate: Date?
    /// The one `watchRequest` is about.
    @ObservationIgnored private var requestID: UUID?
    /// Where the workout was when the Watch didn't do it. That's old news once the workout has moved on.
    @ObservationIgnored private var refusedAt: Moment?
    @ObservationIgnored private var answerTask: Task<Void, Never>?
    @ObservationIgnored private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: WatchWorkout.self)
    )

    /// Without a word for this long, the Watch won't say any more that the workout is over, such as when it was
    /// reset.
    private static let maxSilence: TimeInterval = 4 * 3600
    private static let maxWithdrawnStartCount = 5

    // MARK: - Public Methods
    /// Call at every launch: iOS can start the app in the background just for this.
    func startListening() {
        healthStore.workoutSessionMirroringStartHandler = { @Sendable [weak self] session in
            guard let self else { return }
            Task { @MainActor in
                self.connect(to: session)
            }
            session.delegate = self // after the line above, so what it brings is handled after connecting
        }
    }

    /// The Watch says so itself, also when the link was lost before the workout ended.
    func workoutDidEnd(startedAt startDate: Date) {
        endedStartDate = startDate
        guard update?.progress.startDate == startDate else { return }
        finish()
    }

    /// The workout of that start isn't wanted any more. When the Watch has started it, or does so late, it's
    /// discarded, so there's never a second one next to this iPhone's.
    func withdrawStart(_ id: WorkoutStartRequest.ID) {
        withdrawnStartIDs = (withdrawnStartIDs + [id]).suffix(Self.maxWithdrawnStartCount)
        guard let update, let session, lifecycle == .active, isUnwanted(update) else { return }
        discardUnwanted(update, over: session)
        self.update = nil
        lifecycle = .idle
    }

    /// Call when the app comes to the front.
    func forgetIfAbandoned(at date: Date = .now) {
        guard !isConnected, lifecycle == .active, let update,
              date.timeIntervalSince(update.sentAt) > Self.maxSilence else { return }
        finish()
    }

    // MARK: - Private Methods
    private func connect(to session: HKWorkoutSession) {
        guard session.state != .ended else { return } // it can be over by the time it gets here
        logger.info("The Watch is mirroring a workout")
        self.session = session
        isConnected = true
        // The Watch sends by itself too. This makes sure of it when something was sent before this was ready.
        Task {
            await send(.sendState, over: session)
        }
    }

    /// An iPhone that was asleep gets everything it missed at once. Only the newest counts.
    private func receive(_ data: [Data], from session: HKWorkoutSession) {
        guard session === self.session else { return }
        let updates = data.compactMap { data -> LiveWorkoutUpdate? in
            do {
                return try WatchPayload.decode(LiveWorkoutUpdate.self, from: data)
            } catch {
                logger.error("Couldn't read the Watch's workout: \(error.localizedDescription)")
                return nil
            }
        }
        guard let newest = updates.max(by: { $0.sentAt < $1.sentAt }),
              newest.progress.startDate != endedStartDate else { return }
        if let update, update.sentAt > newest.sentAt { return }
        guard !isUnwanted(newest) else {
            discardUnwanted(newest, over: session)
            return
        }
        if lifecycle != .active {
            forgetRequest() // from before the link closed
        }
        update = newest
        lifecycle = .active
        checkRequest(in: newest)
    }

    private func handleStateChange(of session: HKWorkoutSession, to state: HKWorkoutSessionState) {
        guard session === self.session, state == .ended else { return }
        // Not noted as over for good: if the Watch mirrors it again, it was only the link that ended.
        finish()
    }

    /// A disconnected session can't be used again. The Watch mirrors a new one when it's back.
    private func handleDisconnect(of session: HKWorkoutSession) {
        guard session === self.session else { return }
        logger.info("Lost the Watch's workout")
        self.session = nil
        isConnected = false
        answerDidNotCome(to: requestID)
    }

    private func finish() {
        session = nil
        isConnected = false
        answerTask?.cancel() // what was asked stays on screen while that closes
        lifecycle = update == nil ? .idle : .finished
    }

    // MARK: - Withdrawn starts
    /// Once it has sets someone is doing it, and then it stays.
    private func isUnwanted(_ update: LiveWorkoutUpdate) -> Bool {
        guard let startID = update.startID else { return false }
        return withdrawnStartIDs.contains(startID) && update.progress.loggedSetCount == 0
    }

    private func discardUnwanted(_ update: LiveWorkoutUpdate, over session: HKWorkoutSession) {
        logger.info("The Watch started a workout that isn't wanted any more, discarding it")
        let request = LiveWorkoutRequest(
            action: .discard(loggedSetCount: 0),
            workoutStartDate: update.progress.startDate
        )
        Task {
            await send(.request(request), over: session)
        }
    }

    // MARK: - Requests
    /// One at a time: the next can depend on what the Watch makes of this one.
    private func request(_ action: LiveWorkoutRequest.Action) {
        guard lifecycle == .active, isConnected, let session, let update, watchRequest?.isSending != true else { return }
        let request = LiveWorkoutRequest(action: action, workoutStartDate: update.progress.startDate)
        answerTask?.cancel()
        requestID = request.id
        refusedAt = nil
        watchRequest = .sending(action)

        answerTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(LiveWorkoutRequest.timeLimit))
            } catch {
                return // answered, or the workout is over
            }
            self?.answerDidNotCome(to: request.id)
        }
        Task {
            if await !send(.request(request), over: session) {
                answerDidNotCome(to: request.id)
            }
        }
    }

    @discardableResult
    private func send(_ message: LiveWorkoutMessage, over session: HKWorkoutSession) async -> Bool {
        do {
            try await session.sendToRemoteWorkoutSession(data: WatchPayload.encode(message))
            return true
        } catch {
            logger.error("Couldn't send to the Watch: \(error.localizedDescription)")
            return false
        }
    }

    /// What the Watch did shows in its workout. That counts more than any answer, also when the answer is late or
    /// the same was done on the Watch.
    private func checkRequest(in update: LiveWorkoutUpdate) {
        guard let watchRequest, let requestID else { return }
        let action = watchRequest.action
        if action.isDone(in: update) {
            forgetRequest()
        } else if watchRequest.isSending, update.declinedRequestIDs.contains(requestID) {
            answerTask?.cancel()
            refuse(.declined(action))
        } else if let refusedAt, refusedAt != Moment(update) {
            forgetRequest()
        }
    }

    private func answerDidNotCome(to id: UUID?) {
        guard id == requestID, let watchRequest, watchRequest.isSending, lifecycle == .active else { return }
        answerTask?.cancel()
        refuse(.noAnswer(watchRequest.action))
    }

    private func refuse(_ state: WatchRequestState) {
        watchRequest = state
        refusedAt = update.map(Moment.init)
    }

    private func forgetRequest() {
        answerTask?.cancel()
        watchRequest = nil
        requestID = nil
        refusedAt = nil
    }
}

// MARK: - Moment
extension WatchWorkout {
    /// Where a workout is, without what changes by itself.
    private struct Moment: Equatable {
        let set: WorkoutSetID
        let isResting: Bool
        let isPaused: Bool

        init(_ update: LiveWorkoutUpdate) {
            set = update.progress.currentSetID
            isResting = update.progress.isResting
            isPaused = update.isPaused
        }
    }
}

// MARK: - LiveWorkout
extension WatchWorkout: LiveWorkout {
    var progress: WorkoutProgress? {
        update?.progress
    }

    var isPaused: Bool {
        update?.isPaused ?? false
    }

    var watchConnection: WatchConnection? {
        guard let update else { return nil }
        // Once it's over nothing is missing: the link closes with the workout.
        return isConnected || lifecycle == .finished ? .connected : .lost(lastUpdate: update.sentAt)
    }

    /// Hidden with the connection lost, when it isn't the heart rate any more.
    var currentHeartRate: Int? {
        isConnected ? update?.heartRate : nil
    }

    var currentActiveEnergy: Int? {
        isConnected ? update?.activeEnergy : nil
    }

    var workoutStartDate: Date? {
        update.map { $0.sentAt.addingTimeInterval(-$0.elapsedTime) }
    }

    func elapsedTime(at date: Date) -> TimeInterval {
        guard let update else { return 0 }
        let sinceUpdate = update.isPaused ? 0 : max(0, date.timeIntervalSince(update.sentAt))
        return update.elapsedTime + sinceUpdate
    }

    func dismissSummary() {
        guard lifecycle == .finished else { return }
        forgetRequest()
        update = nil
        lifecycle = .idle
    }

    // MARK: - Done by the Watch
    @discardableResult
    func logSet(_ set: WorkoutSetID, reps: Int, weight: Double) -> Bool {
        request(.logSet(set, reps: reps, weight: weight))
        return false
    }

    func finishRest() {
        guard let progress, progress.isResting else { return }
        request(.skipRest(before: progress.currentSetID))
    }

    func swapCurrentExercise(with exercise: Exercise) {
        guard let progress, progress.canSwap else { return }
        request(.swapExercise(before: progress.currentSetID, with: exercise.id))
    }

    func pauseWorkout() {
        request(.pause)
    }

    func resumeWorkout() {
        request(.resume)
    }

    func endWorkout() {
        request(.end)
    }

    func discardActiveWorkout() {
        guard let progress else { return }
        request(.discard(loggedSetCount: progress.loggedSetCount))
    }

    func addExercises(_ exercises: [Exercise]) {
        guard let progress, progress.isFreestyle else { return }
        let newExercises = exercises.filter { !progress.contains($0) }
        guard !newExercises.isEmpty else { return }
        request(.addExercises(newExercises))
    }

    func moveToNextExercise() {
        guard let progress, progress.canMoveOn else { return }
        request(.moveToNextExercise(from: progress.currentExerciseID))
    }

    func switchExercise(to exercise: Exercise) {
        guard let progress, progress.isFreestyle, progress.currentExercise?.id != exercise.id else { return }
        request(.switchExercise(to: exercise.id))
    }

    func removeExercise(_ exercise: Exercise) {
        guard let progress, progress.isFreestyle, progress.loggedSets(of: exercise).isEmpty else { return }
        request(.removeExercise(exercise.id))
    }

    func setRestTime(_ restTime: TimeInterval) {
        guard let progress, progress.isFreestyle, let exercise = progress.currentExercise,
              exercise.restBetweenSets != restTime else { return }
        request(.setRestTime(restTime, during: exercise.id))
    }

    // MARK: - Not from the iPhone
    // The Watch runs the workout, and its screens here don't offer any of this.
    var interruptedProgress: WorkoutProgress? { nil }

    func forgetHeartRate() {}
    func startWorkout(template: Workout, isFreestyle: Bool) async {}
    func discardWorkout() {}
    func putBackInterruptedWorkout() {}
    func recoverActiveWorkout() async {}
    func waitForRecovery() async {}
    func resumeInterruptedWorkout(_ interrupted: WorkoutProgress) {}
    func discardUnfinishedWorkout() {}
}

// MARK: - HKWorkoutSessionDelegate
extension WatchWorkout: HKWorkoutSessionDelegate {

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        Task { @MainActor in
            handleStateChange(of: workoutSession, to: toState)
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: any Error) {}

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        Task { @MainActor in
            receive(data, from: workoutSession)
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: (any Error)?) {
        Task { @MainActor in
            handleDisconnect(of: workoutSession)
        }
    }
}
