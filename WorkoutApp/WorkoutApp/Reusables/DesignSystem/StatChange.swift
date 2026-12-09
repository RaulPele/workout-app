//
//  StatChange.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - StatChange
/// How a number moved against an earlier period, e.g. "+6%", "+19 min" or "Same as last week",
/// shown by `StatChangeView`. Home's "This week" card and Progress's volume card build theirs from
/// the stats engine's comparisons.
struct StatChange: Equatable {

    // MARK: - Direction
    enum Direction: Equatable {
        case up
        case down
        /// Close enough to call it the same, e.g. within half a percent.
        case same
    }

    // MARK: - Properties
    let direction: Direction
    /// "+8% vs last week", "−12%", "Same".
    let text: String
    /// "Up 8% on the same days last week".
    let accessibilityLabel: String
}
