//
//  HomeWeekStat.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - HomeWeekStat
/// One number on Home's "This week" card, e.g. "3h 28m · Time · ↑ +19 min".
struct HomeWeekStat: Identifiable, Equatable {

    // MARK: - Properties
    /// "Workouts", "Time", "Volume".
    let label: String
    /// "4", "3h 28m", "22.9 t".
    let value: String
    /// "4", "3 hours, 28 minutes", "22.9 tonnes".
    let accessibilityValue: String
    /// Against the same days last week; `nil` when there's nothing to compare with.
    let change: StatChange?

    var id: String { label }
}
