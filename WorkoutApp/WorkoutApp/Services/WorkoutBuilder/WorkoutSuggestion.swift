//
//  WorkoutSuggestion.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutSuggestion
/// What came of asking for a workout.
enum WorkoutSuggestion: Hashable {
    case workout(SuggestedWorkout)
    /// Everything that fits is in it, and it's still clearly shorter than asked for.
    case tooFewExercises(SuggestedWorkout)
    /// No exercise fits. Any one of `helpfulEquipment` changes that; empty when more equipment wouldn't help.
    case nothing(helpfulEquipment: [TrainingEquipment])

    // MARK: - Properties
    var suggestedWorkout: SuggestedWorkout? {
        switch self {
        case .workout(let suggested), .tooFewExercises(let suggested): suggested
        case .nothing: nil
        }
    }
}
