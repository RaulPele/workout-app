//
//  LiveWorkout.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - LiveWorkout
/// The workout that's running, as the iPhone's workout screens see it: what they show, and what they can ask
/// for. `WorkoutManager` runs one on this iPhone.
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
    var workoutStartDate: Date? { get }
    /// The workout's time so far, without its pauses.
    func elapsedTime(at date: Date) -> TimeInterval

    // MARK: - Starting
    /// Also retries after a failed start, keeping the sets.
    func startWorkout(template: Workout) async
    /// Gives up on a workout that failed to start.
    func discardWorkout()

    // MARK: - While it runs
    func logSet(reps: Int, weight: Double)
    /// Skips what's left of the rest.
    func finishRest()
    func swapCurrentExercise(with exercise: Exercise)
    func pauseWorkout()
    func resumeWorkout()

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
    var currentHeartRate: Int? {
        heartRate > 0 ? Int(heartRate.rounded()) : nil
    }
}
