//
//  NewBest.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - NewBest
/// A PR to celebrate: the best set of an exercise, and how far it beat every earlier session.
struct NewBest: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    let definition: ExerciseDefinition
    let performedSet: PerformedSet
    /// 0.04 for an est. 1RM 4% over the previous best.
    let gain: Double

    var id: ExerciseKey { ExerciseKey(definition) }

    // MARK: - Initializers
    /// `nil` when the record has no PR.
    init?(record: ExerciseSessionRecord) {
        let prSets = record.sets.filter(record.isPR)
        let best = prSets.reduce(prSets.first) { best, set in
            guard let best else { return set }
            return set.isBetterSet(than: best) ? set : best
        }
        guard let best, let estimate = best.estimatedOneRepMax,
              let previousBest = record.previousBestEstimatedOneRepMax, previousBest > 0 else { return nil }
        definition = record.definition
        performedSet = best
        gain = estimate / previousBest - 1
    }
}
