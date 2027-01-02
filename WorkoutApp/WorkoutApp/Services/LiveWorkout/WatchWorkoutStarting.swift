//
//  WatchWorkoutStarting.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation

// MARK: - WatchWorkoutStarting
/// Starts workouts on the Watch. That it worked only shows in `WatchWorkout`, once the Watch sends the workout.
@MainActor
protocol WatchWorkoutStarting: AnyObject {
    /// There's a Watch with the app on it. It can still be out of reach, or on its charger.
    var isAvailable: Bool { get }
    /// Why the Watch didn't start the last one it was asked to. `nil` when it didn't say.
    var refusal: WorkoutStartRefusal? { get }

    /// Opens the Watch app with the workout.
    func start(_ workout: Workout, isFreestyle: Bool) -> WorkoutStartRequest.ID
    /// The Watch has started it, or is out of time. When it does start it after all, that's still fine.
    func stopWaiting(for id: WorkoutStartRequest.ID)
    /// It isn't wanted any more: when the Watch does start it after all, it's discarded.
    func giveUp(on id: WorkoutStartRequest.ID)
}
