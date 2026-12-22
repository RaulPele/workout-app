//
//  DragonStage.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - DragonStage
/// How grown the dragon is. Workouts decide it, not the streak, so he never shrinks back.
enum DragonStage: String, CaseIterable, Identifiable, Sendable {
    case egg
    case hatchling
    case young
    case champion

    // MARK: - Properties
    var id: Self { self }

    /// "Egg", "Hatchling", "Young", "Champion".
    var title: String {
        rawValue.capitalized
    }

    /// The workouts it takes to get here.
    var requiredWorkouts: Int {
        switch self {
        case .egg: 0
        case .hatchling: 1
        case .young: 100
        case .champion: 250
        }
    }

    /// The stage whose body is drawn for this one. The champion has no art yet, so he keeps the
    /// young dragon's.
    var drawn: DragonStage {
        self == .champion ? .young : self
    }

    // MARK: - Initializers
    init(workoutCount: Int) {
        self = Self.allCases.last { $0.requiredWorkouts <= workoutCount } ?? .egg
    }
}
