//
//  MuscleGroupCategory.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - MuscleGroupCategory
/// The six groups "Sets by muscle group" charts, each covering some of the catalog's muscles.
/// Neck isn't in any group.
enum MuscleGroupCategory: String, CaseIterable, Identifiable, Sendable {
    case chest
    case back
    case legs
    case shoulders
    case arms
    case core

    // MARK: - Properties
    var id: Self { self }

    var title: String {
        rawValue.capitalized
    }

    // MARK: - Initializers
    /// The group `muscle` belongs to, or `nil` for neck.
    init?(muscle: MuscleGroup) {
        switch muscle {
        case .chest:
            self = .chest
        case .lats, .middleBack, .lowerBack, .traps:
            self = .back
        case .quadriceps, .hamstrings, .glutes, .calves, .abductors, .adductors:
            self = .legs
        case .shoulders:
            self = .shoulders
        case .biceps, .triceps, .forearms:
            self = .arms
        case .abdominals:
            self = .core
        case .neck:
            return nil
        }
    }
}

// MARK: - ExerciseDefinition
extension ExerciseDefinition {

    /// The groups this exercise's primary muscles belong to, each once.
    var primaryMuscleGroupCategories: Set<MuscleGroupCategory> {
        Set(primaryMuscles.compactMap(MuscleGroupCategory.init(muscle:)))
    }
}
