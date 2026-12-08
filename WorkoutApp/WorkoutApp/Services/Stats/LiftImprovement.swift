//
//  LiftImprovement.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - LiftImprovement
/// The fastest-improving lift over a range: "Bench press is up 7.5 kg in 8 weeks."
struct LiftImprovement: Equatable, Sendable {

    // MARK: - Properties
    let key: ExerciseKey
    let definition: ExerciseDefinition
    /// The best est. 1RM before the range, or the first session's in it for a lift that's new
    /// there.
    let baselineEstimatedOneRepMax: Double
    /// The best est. 1RM in the range.
    let bestEstimatedOneRepMax: Double
    /// Sessions in the range with an est. 1RM; at least 3.
    let sessionCount: Int

    /// Kilograms gained, always above zero.
    var gain: Double {
        bestEstimatedOneRepMax - baselineEstimatedOneRepMax
    }

    /// e.g. 0.08 for +8%.
    var gainRatio: Double {
        gain / baselineEstimatedOneRepMax
    }
}
