//
//  Achievement.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - Achievement
/// The 12 achievements, roughly from the first to unlock to the last. Nothing about them is
/// stored: `WorkoutStats.achievements()` works out each one's progress and unlock from the
/// sessions.
///
/// The targets come from a year of `SampleHistory`: at 3–4 workouts a week, about five unlock in
/// the first month and the last one after about ten months. 1, 100 and 250 workouts aren't here on
/// purpose: those are the dragon's own moments (`DragonStage`).
enum Achievement: String, CaseIterable, Identifiable, Sendable {
    case fullSet
    case newBest
    case kindling
    case warmedUp
    case slowBurn
    case wellRounded
    case regular
    case eternalFlame
    case heavyHaul
    case recordBreaker
    case levelUp
    case oldHand

    // MARK: - Properties
    var id: Self { self }

    var title: String {
        switch self {
        case .fullSet: "Full Set"
        case .newBest: "New Best"
        case .kindling: "Kindling"
        case .warmedUp: "Warmed Up"
        case .slowBurn: "Slow Burn"
        case .wellRounded: "Well Rounded"
        case .regular: "Regular"
        case .eternalFlame: "Eternal Flame"
        case .heavyHaul: "Heavy Haul"
        case .recordBreaker: "Record Breaker"
        case .levelUp: "Level Up"
        case .oldHand: "Old Hand"
        }
    }

    /// What it takes: "Finish 10 workouts".
    var requirement: String {
        switch self {
        case .fullSet: "All six muscle groups in one week"
        case .newBest: "Set your first PR"
        case .kindling, .slowBurn, .eternalFlame: "Reach a \(Int(target))-day streak"
        case .warmedUp, .regular, .oldHand: "Finish \(Int(target)) workouts"
        case .wellRounded: "All six groups, \(Int(target)) weeks in a row"
        case .heavyHaul: "Lift \(Int(target / 1000)) tonnes in total"
        case .recordBreaker: "Set \(Int(target)) PRs"
        case .levelUp: "Raise one lift's est. 1RM by \(Int((target * 100).rounded()))%"
        }
    }

    /// An SF Symbol.
    var systemImage: String {
        switch self {
        case .fullSet: "square.grid.3x2.fill"
        case .newBest: "star.fill"
        case .kindling: "flame"
        case .warmedUp: "dumbbell.fill"
        case .slowBurn: "flame.fill"
        case .wellRounded: "circle.hexagongrid.fill"
        case .regular: "calendar"
        case .eternalFlame: "infinity"
        case .heavyHaul: "scalemass.fill"
        case .recordBreaker: "trophy.fill"
        case .levelUp: "chart.line.uptrend.xyaxis"
        case .oldHand: "medal.fill"
        }
    }

    /// What it takes, from this much on: muscle groups, PRs, streak days, workouts, weeks,
    /// kilograms, or the share a lift gained (0.4 is 40%).
    var target: Double {
        switch self {
        case .fullSet: Double(MuscleGroupCategory.allCases.count)
        case .newBest: 1
        case .kindling: 7
        case .warmedUp: 10
        case .slowBurn: 30
        case .wellRounded: 8
        case .regular: 50
        case .eternalFlame: 100
        case .heavyHaul: 500_000
        case .recordBreaker: 50
        // Less can be a single dumbbell step on a light lift: 6 to 8 kg is 33%.
        case .levelUp: 0.4
        case .oldHand: 150
        }
    }

    /// What it unlocks for the dragon.
    var reward: AchievementReward? {
        switch self {
        case .warmedUp: .cap
        case .slowBurn: .scarf
        default: nil
        }
    }
}
