//
//  StatItem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - StatItem
/// One total in a stat grid, e.g. "54:12 · Duration" in a session or "86 · Workouts" on Profile.
struct StatItem: Identifiable, Equatable {
    let label: String
    /// `nil` when it wasn't recorded or isn't known yet, e.g. no heart rate from HealthKit.
    /// The grid shows a dash.
    let value: String?

    var id: String { label }
}
