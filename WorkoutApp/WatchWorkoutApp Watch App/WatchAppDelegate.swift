//
//  WatchAppDelegate.swift
//  WatchWorkoutApp Watch App
//

import HealthKit
import WatchKit

/// Owns the `WorkoutManager` so workout recovery can run as soon as the app launches, the `WorkoutLibrary` it
/// delivers finished workouts to, and what starts the iPhone's workouts.
final class WatchAppDelegate: NSObject, WKApplicationDelegate {

    // MARK: - Properties
    let workoutLibrary: WorkoutLibrary
    let workoutManager: WorkoutManager
    private let phoneStartReceiver: PhoneStartReceiver

    // MARK: - Initializers
    override init() {
        let phoneCommunicator = PhoneCommunicator()
        let workoutLibrary = WorkoutLibrary(phoneCommunicator: phoneCommunicator)
        let workoutManager = WorkoutManager(
            hapticPlayer: WatchHapticPlayer(),
            sessionDelivery: workoutLibrary,
            mirror: PhoneMirror(onEnd: workoutLibrary.workoutDidEnd)
        )
        self.workoutLibrary = workoutLibrary
        self.workoutManager = workoutManager
        phoneStartReceiver = PhoneStartReceiver(phoneCommunicator: phoneCommunicator, workoutManager: workoutManager)
        super.init()
    }

    // MARK: - WKApplicationDelegate
    func applicationDidFinishLaunching() {
        Task {
            await workoutManager.recoverActiveWorkoutIfNeeded()
        }
    }

    /// The iPhone opened the app to start a workout. This doesn't say which: that comes as a `WorkoutStartRequest`,
    /// before or after, and `PhoneStartReceiver` starts it.
    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {}

    /// Called when the system relaunches the app after it crashed during a workout session.
    func handleActiveWorkoutRecovery() {
        Task {
            await workoutManager.recoverActiveWorkout()
        }
    }
}
