//
//  ExerciseListGroup.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - ExerciseListGroup
/// A chip in the exercise list's filter bar, next to "All".
enum ExerciseListGroup: Hashable {
    case yours
    case muscle(MuscleGroup)

    // MARK: - Properties
    /// The most trained muscles first, so they're there without scrolling the bar.
    static let choices: [ExerciseListGroup] = [.yours] + [
        MuscleGroup.chest, .shoulders, .triceps, .lats, .quadriceps, .biceps, .hamstrings, .glutes, .abdominals,
        .middleBack, .lowerBack, .calves, .traps, .forearms, .abductors, .adductors, .neck
    ].map(Self.muscle)

    var title: String {
        switch self {
        case .yours: "Yours"
        case .muscle(let muscle): muscle.displayName
        }
    }

    // MARK: - Methods
    func contains(_ item: ExerciseListItem) -> Bool {
        switch self {
        case .yours: item.isYours
        case .muscle(let muscle): item.definition.primaryMuscles.contains(muscle)
        }
    }
}
