//
//  ExerciseHistory.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - ExerciseHistory
/// Every session of one exercise, oldest first: what Exercise detail shows.
struct ExerciseHistory: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    let key: ExerciseKey
    /// Oldest first. Never empty.
    let records: [ExerciseSessionRecord]

    var id: ExerciseKey { key }

    // MARK: - Computed Properties
    /// The definition from the latest session, for the name, muscles and equipment.
    var definition: ExerciseDefinition {
        records[records.count - 1].definition
    }

    var sessionCount: Int {
        records.count
    }

    var lastDone: Date {
        records[records.count - 1].date
    }

    var latestRecord: ExerciseSessionRecord {
        records[records.count - 1]
    }

    /// The highest est. 1RM of any session, or `nil` when no set ever qualified.
    var bestEstimatedOneRepMax: Double? {
        records.compactMap(\.estimatedOneRepMax).max()
    }

    /// The latest session's est. 1RM.
    var latestEstimatedOneRepMax: Double? {
        records.last { $0.estimatedOneRepMax != nil }?.estimatedOneRepMax
    }

    /// The best set of any session, by est. 1RM, then weight, then reps.
    var bestSet: PerformedSet? {
        records.compactMap(\.bestSet).reduce(nil) { best, set in
            guard let best else { return set }
            return set.isBetterSet(than: best) ? set : best
        }
    }

    /// No set was ever done with weight: show best reps rather than a 1RM.
    var isBodyweight: Bool {
        !records.contains { record in record.sets.contains { $0.weight > 0 } }
    }

    /// Sessions on or after `date`, oldest first, e.g. the last 12 weeks for the 1RM chart.
    func records(since date: Date) -> [ExerciseSessionRecord] {
        records.filter { $0.date >= date }
    }
}
