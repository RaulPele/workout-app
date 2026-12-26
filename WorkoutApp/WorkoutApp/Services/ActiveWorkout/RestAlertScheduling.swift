//
//  RestAlertScheduling.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

// MARK: - Protocol
/// Tells the user that the rest is over while the app isn't in front. The Watch has none: its haptic is felt
/// on the wrist.
@MainActor
protocol RestAlertScheduling {
    /// Sets the alert for the end of `progress`'s rest, in place of any earlier one.
    func schedule(for progress: WorkoutProgress)
    /// The rest was skipped or paused, or the workout is over.
    func cancel()
}
