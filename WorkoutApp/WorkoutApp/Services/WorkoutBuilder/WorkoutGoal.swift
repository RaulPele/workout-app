//
//  WorkoutGoal.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutGoal
enum WorkoutGoal: String, Codable, CaseIterable, Hashable {
    case muscle
    case strength
    case endurance

    // MARK: - Properties
    var displayName: String { rawValue.capitalized }

    var sets: ClosedRange<Int> {
        switch self {
        case .muscle: 3...4
        case .strength: 4...5
        case .endurance: 2...3
        }
    }

    var reps: ClosedRange<Int> {
        switch self {
        case .muscle: 8...12
        case .strength: 3...6
        case .endurance: 15...20
        }
    }

    var restSeconds: Int {
        switch self {
        case .muscle: 90
        case .strength: 150
        case .endurance: 45
        }
    }

    /// For the shortest workouts, which would otherwise be mostly rest.
    var shortRestSeconds: Int {
        switch self {
        case .muscle: 60
        case .strength: 105
        case .endurance: 30
        }
    }
}
