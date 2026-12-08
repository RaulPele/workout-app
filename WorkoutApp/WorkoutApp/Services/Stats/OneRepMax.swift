//
//  OneRepMax.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - OneRepMax
/// Estimated one-rep max with the Epley formula: weight × (1 + reps / 30).
///
/// Only weighted sets of 1–12 reps count: the estimate drifts at high reps, and bodyweight sets
/// (weight 0) have no load to estimate from. 82.5 kg × 5 gives 96.25 kg, 77.5 kg × 6 gives 93 kg.
enum OneRepMax {

    /// Rep counts the estimate is trusted for.
    static let repRange = 1...12

    /// The estimate in kilograms, or `nil` for a bodyweight set or one outside `repRange`.
    static func estimate(weight: Double, reps: Int) -> Double? {
        guard weight > 0, repRange.contains(reps) else { return nil }
        return weight * (1 + Double(reps) / 30)
    }
}

// MARK: - PerformedSet
extension PerformedSet {

    /// Epley estimate for this set. See `OneRepMax`.
    var estimatedOneRepMax: Double? {
        OneRepMax.estimate(weight: weight, reps: reps)
    }

    /// Whether this set beats `other` as a "best set": higher est. 1RM first, then heavier, then
    /// more reps (which is what decides between bodyweight sets).
    func isBetterSet(than other: PerformedSet) -> Bool {
        let lhs = (estimatedOneRepMax ?? -1, weight, reps)
        let rhs = (other.estimatedOneRepMax ?? -1, other.weight, other.reps)
        return lhs > rhs
    }
}
