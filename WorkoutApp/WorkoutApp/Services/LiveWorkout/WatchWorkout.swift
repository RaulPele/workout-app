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
/// The workout that's running on the Watch, as it last said. This iPhone only shows it.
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
    private var isConnected = false

    @ObservationIgnored private let healthStore = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    /// When the last workout known to be over started. Updates of it that come in late are ignored.
    @ObservationIgnored private var endedStartDate: Date?
    @ObservationIgnored private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: WatchWorkout.self)
    )

    /// Without a word for this long, the Watch won't say any more that the workout is over, such as when it was
    /// reset.
    private static let maxSilence: TimeInterval = 4 * 3600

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
        session.sendToRemoteWorkoutSession(data: Data([1])) { @Sendable [logger] success, error in
            if !success {
                logger.error("Couldn't ask the Watch for its workout: \(error?.localizedDescription ?? "no reason given")")
            }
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
        update = newest
        lifecycle = .active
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
    }

    private func finish() {
        session = nil
        isConnected = false
        lifecycle = update == nil ? .idle : .finished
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
        update = nil
        lifecycle = .idle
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
    func logSet(reps: Int, weight: Double) {}
    func finishRest() {}
    func swapCurrentExercise(with exercise: Exercise) {}
    func pauseWorkout() {}
    func resumeWorkout() {}
    func addExercises(_ exercises: [Exercise]) {}
    func moveToNextExercise() {}
    func switchExercise(to exercise: Exercise) {}
    func removeExercise(_ exercise: Exercise) {}
    func setRestTime(_ restTime: TimeInterval) {}
    func endWorkout() {}
    func discardActiveWorkout() {}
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
