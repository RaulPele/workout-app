//
//  WatchAppDelegate.swift
//  WatchWorkoutApp Watch App
//

import WatchKit

/// Owns the `WorkoutManager` so workout recovery can run as soon as the app launches, and the
/// `WorkoutLibrary` it delivers finished workouts to.
final class WatchAppDelegate: NSObject, WKApplicationDelegate {

    // MARK: - Properties
    let workoutLibrary: WorkoutLibrary
    let workoutManager: WorkoutManager

    // MARK: - Initializers
    override init() {
        let workoutLibrary = WorkoutLibrary()
        self.workoutLibrary = workoutLibrary
        workoutManager = WorkoutManager(
            hapticPlayer: WatchHapticPlayer(),
            sessionDelivery: workoutLibrary,
            mirror: PhoneMirror(onEnd: workoutLibrary.workoutDidEnd)
        )
        super.init()
    }

    // MARK: - WKApplicationDelegate
    func applicationDidFinishLaunching() {
        Task {
            await workoutManager.recoverActiveWorkoutIfNeeded()
        }
    }

    /// Called when the system relaunches the app after it crashed during a workout session.
    func handleActiveWorkoutRecovery() {
        Task {
            await workoutManager.recoverActiveWorkout()
        }
    }
}
