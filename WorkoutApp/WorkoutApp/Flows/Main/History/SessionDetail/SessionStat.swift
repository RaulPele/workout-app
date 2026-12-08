//
//  SessionStat.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - SessionStat
/// One total in a session's stats card, e.g. "54:12 · Duration".
struct SessionStat: Identifiable, Equatable {
    let label: String
    /// `nil` when it wasn't recorded, e.g. no heart rate from HealthKit. The card shows a dash.
    let value: String?

    var id: String { label }
}
