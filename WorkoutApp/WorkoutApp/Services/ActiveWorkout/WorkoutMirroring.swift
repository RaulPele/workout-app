//
//  WorkoutMirroring.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation
import HealthKit

// MARK: - WorkoutMirroring
/// Shows a running workout on another device. Only the Watch has one: Apple mirrors workouts from the Watch to
/// the iPhone, never the other way. The workout itself never waits for it, and carries on the same when it fails.
@MainActor
protocol WorkoutMirroring: AnyObject {
    /// Call once the workout is running, also after recovering it.
    /// - Parameter makeUpdate: The workout's state at that moment.
    func start(_ session: HKWorkoutSession, startDate: Date, makeUpdate: @escaping () -> LiveWorkoutUpdate?)
    /// Something changed that the other device shows.
    func stateDidChange()
    /// The other device waits for the state: it has just connected, or asked for something. Sends it at once.
    func updateWasRequested()
    /// The other device looks for a workout. Connects now if it was waiting to try again, and sends the state.
    func showNow()
    /// The link is gone, but the workout isn't.
    func sessionDidDisconnect(_ session: HKWorkoutSession)
    /// The workout is over, saved or not.
    func stop()
}
