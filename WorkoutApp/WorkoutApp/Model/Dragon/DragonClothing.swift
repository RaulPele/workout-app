//
//  DragonClothing.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - DragonClothing
/// The dragon's wardrobe. The sweatband is his from the start; an achievement unlocks each of the
/// others.
enum DragonClothing: String, CaseIterable, Identifiable, Sendable {
    case sweatband
    case cap
    case scarf

    // MARK: - Properties
    var id: Self { self }

    /// "Sweatband", "Cap", "Scarf".
    var title: String {
        rawValue.capitalized
    }

    /// The reward that has to be unlocked before he can wear it. `nil` when it's his already.
    var reward: AchievementReward? {
        switch self {
        case .sweatband: nil
        case .cap: .cap
        case .scarf: .scarf
        }
    }
}
