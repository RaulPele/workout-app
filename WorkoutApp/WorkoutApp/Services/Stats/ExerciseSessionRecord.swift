//
//  ExerciseSessionRecord.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - ExerciseSessionRecord
/// One exercise in one session: a point on the est. 1RM chart and a row of "Recent sessions".
/// When a workout lists the same exercise twice, its sets are merged here.
struct ExerciseSessionRecord: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    let sessionID: UUID
    /// The session's end, or its start when it has no end.
    let date: Date
    /// The definition as it was saved with this session.
    let definition: ExerciseDefinition
    let sets: [PerformedSet]
    /// Sets whose est. 1RM beat the best of every earlier session of this exercise.
    let prSetIDs: Set<UUID>

    var id: UUID { sessionID }

    // MARK: - Computed Properties
    /// The best set by est. 1RM, then weight, then reps, e.g. "82.5 × 5". `nil` with no sets.
    var bestSet: PerformedSet? {
        sets.reduce(nil) { best, set in
            guard let best else { return set }
            return set.isBetterSet(than: best) ? set : best
        }
    }

    /// The session's highest est. 1RM, or `nil` when no set qualifies (bodyweight or 13+ reps).
    var estimatedOneRepMax: Double? {
        sets.compactMap(\.estimatedOneRepMax).max()
    }

    /// Kilograms lifted (reps × weight).
    var volume: Double {
        sets.reduce(0) { $0 + Double($1.reps) * $1.weight }
    }

    var isPR: Bool {
        !prSetIDs.isEmpty
    }
}
