//
//  AchievementReward.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - AchievementReward
/// Something for the dragon to wear, unlocked by an achievement. His sweatband is his from the
/// start, so it isn't here.
enum AchievementReward: String, CaseIterable, Identifiable, Sendable {
    case cap
    case scarf

    // MARK: - Properties
    var id: Self { self }

    /// "Cap", "Scarf".
    var title: String {
        rawValue.capitalized
    }

    /// The achievement that unlocks it.
    var achievement: Achievement? {
        Achievement.allCases.first { $0.reward == self }
    }
}
