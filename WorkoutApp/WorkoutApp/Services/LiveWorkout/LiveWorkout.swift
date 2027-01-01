//
//  LiveWorkout.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation
import HealthKit

// MARK: - LiveWorkout
/// The workout that's running, as the iPhone's workout screens see it: what they show, and what they can ask
/// for. `WorkoutManager` runs one on this iPhone, and `WatchWorkout` shows the one on the Watch.
///
/// The screens go through this rather than the manager, so they can show a workout that runs somewhere else.
@MainActor
protocol LiveWorkout: AnyObject {

    // MARK: - State
    var lifecycle: WorkoutLifecycle { get }
    /// `nil` when no workout is running.
    var progress: WorkoutProgress? { get }
    var isPaused: Bool { get }
    /// Beats per minute. `nil` without a reading, which is usual with no Apple Watch or strap on.
    var currentHeartRate: Int? { get }
    /// Kilocalories so far. `nil` without a reading.
    var currentActiveEnergy: Int? { get }
    /// `nil` for a workout that runs on this iPhone.
    var watchConnection: WatchConnection? { get }
    /// What was last asked of the Watch, until it has done it. `nil` for a workout that runs on this iPhone, which
    /// does everything right away.
    var watchRequest: WatchRequestState? { get }
    /// Call when the iPhone locks, which can stop new readings: an old one isn't the heart rate any more.
    func forgetHeartRate()
    var workoutStartDate: Date? { get }
    /// The workout's time so far, without its pauses.
    func elapsedTime(at date: Date) -> TimeInterval

    // MARK: - Starting
    /// Also retries after a failed start, keeping the sets.
    /// - Parameter isFreestyle: Nothing is planned. Exercises are added along the way, and only End ends it.
    func startWorkout(template: Workout, isFreestyle: Bool) async
    /// Gives up on a workout that failed to start.
    func discardWorkout()
    /// The same for one that was resumed: it's unfinished again, with its sets.
    func putBackInterruptedWorkout()

    // MARK: - After the app closed during a workout
    /// The workout it closed on, when that can't simply carry on. It's kept until it's resumed or discarded,
    /// but starting another workout overwrites it.
    var interruptedProgress: WorkoutProgress? { get }
    /// Picks up the workout the app closed on: it carries on, or it becomes `interruptedProgress`.
    func recoverActiveWorkout() async
    /// Returns once a recovery that's under way is done.
    func waitForRecovery() async
    /// Makes it the current workout again, with its sets. `startWorkout(template:isFreestyle:)` then starts it.
    func resumeInterruptedWorkout(_ interrupted: WorkoutProgress)
    /// Deletes its sets, and the workout Apple Health may have saved for it.
    func discardUnfinishedWorkout()

    // MARK: - While it runs
    /// Nothing is logged if `set` isn't the current one any more.
    /// - Returns: Whether it's logged. `false` while that's still up to the Watch.
    @discardableResult
    func logSet(_ set: WorkoutSetID, reps: Int, weight: Double) -> Bool
    /// Skips what's left of the rest.
    func finishRest()
    func swapCurrentExercise(with exercise: Exercise)
    func pauseWorkout()
    func resumeWorkout()

    // MARK: - Freestyle
    // These do nothing in a planned workout.
    /// Lines them up after the others. The first one starts right away when there's no current exercise.
    func addExercises(_ exercises: [Exercise])
    /// Goes to the next exercise that's lined up, or to none. Skips what's left of the rest.
    func moveToNextExercise()
    /// Goes to any added exercise. One with logged sets carries on from them. Skips what's left of the rest.
    func switchExercise(to exercise: Exercise)
    /// Takes out an exercise that has no logged sets.
    func removeExercise(_ exercise: Exercise)
    /// Sets the rest of the current exercise and of those without sets. A rest that's running gets it too, and
    /// ends if it has lasted that long already.
    func setRestTime(_ restTime: TimeInterval)

    // MARK: - Ending
    /// Ends the workout and saves it. `lifecycle` goes to `.saving`, then `.finished` or `.saveFailed`.
    func endWorkout()
    /// Ends the workout without saving anything.
    func discardActiveWorkout()
    /// Puts a finished workout away, ready for the next.
    func dismissSummary()
}

// MARK: - WorkoutManager
extension WorkoutManager: LiveWorkout {
    var watchConnection: WatchConnection? { nil }
    var watchRequest: WatchRequestState? { nil }

    func discardUnfinishedWorkout() {
        guard let startDate = interruptedProgress?.startDate else { return }
        discardInterruptedWorkout()
        Task { await deleteHealthWorkout(startedAt: startDate) }
    }

    /// When the app doesn't come back for a workout, the system ends it and saves what it has. Only that one
    /// starts at the very moment the discarded one did, and an app can only delete workouts of its own.
    private func deleteHealthWorkout(startedAt startDate: Date) async {
        let sameStart = HKQuery.predicateForSamples(
            withStart: startDate.addingTimeInterval(-1),
            end: startDate.addingTimeInterval(1),
            options: .strictStartDate
        )
        let ownWorkouts = NSCompoundPredicate(andPredicateWithSubpredicates: [
            sameStart,
            HKQuery.predicateForObjects(from: .default())
        ])
        do {
            let count = try await healthStore.deleteObjects(of: .workoutType(), predicate: ownWorkouts)
            logger.info("Deleted \(count) workouts from Apple Health for the discarded one")
        } catch {
            logger.error("Failed to delete the discarded workout from Apple Health: \(error.localizedDescription)")
        }
    }
}
