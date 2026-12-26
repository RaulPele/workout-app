//
//  WorkoutHaptic.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

// MARK: - WorkoutHaptic
/// What `WorkoutManager` lets the user feel.
enum WorkoutHaptic {
    /// The workout started or resumed, or a rest is over.
    case start
    /// The workout was paused.
    case stop
    /// The workout was saved.
    case success
    /// The workout couldn't be started or saved.
    case failure
}
