//
//  WorkoutBarContent.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - WorkoutBarContent
/// What the bar above the tabs says about the running workout.
struct WorkoutBarContent: Equatable {

    // MARK: - Clock
    enum Clock {
        case elapsedTime
        case restCountdown
    }

    // MARK: - Properties
    let title: String
    let subtitle: String
    let systemImage: String
    /// `nil` when there's no time to show.
    let clock: Clock?
    /// The icon isn't in the accent color: what it says isn't up to date.
    var isMuted = false
}
