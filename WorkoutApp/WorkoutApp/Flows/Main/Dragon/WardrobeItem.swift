//
//  WardrobeItem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - WardrobeItem
/// One thing in the dragon's wardrobe: worn, ready to put on, or still to be unlocked.
struct WardrobeItem: Identifiable, Equatable {

    // MARK: - Status
    enum Status: Equatable {
        case worn
        case available
        /// `requirement` is what unlocks it, "Finish 10 workouts", and `progress` how far that is,
        /// "7 of 10".
        case locked(requirement: String, progress: String)
    }

    // MARK: - Properties
    let clothing: DragonClothing
    let status: Status

    var id: DragonClothing { clothing }

    // MARK: - Computed Properties
    var isWorn: Bool {
        status == .worn
    }

    var isLocked: Bool {
        if case .locked = status { true } else { false }
    }

    /// "Wearing", "Put on", "Finish 10 workouts".
    var caption: String {
        switch status {
        case .worn: "Wearing"
        case .available: "Put on"
        case .locked(let requirement, _):
            // Keeps "30-day" on one line in a narrow tile.
            requirement.replacing("-", with: "\u{2011}")
        }
    }

    /// "Wearing", "Not wearing", "Locked. Finish 10 workouts. 7 of 10".
    var accessibilityValue: String {
        switch status {
        case .worn: "Wearing"
        case .available: "Not wearing"
        case .locked(let requirement, let progress): "Locked. \(requirement). \(progress)"
        }
    }

    // MARK: - Initializers
    /// - Parameter achievements: every achievement with its progress, from the stats engine.
    init(clothing: DragonClothing, outfit: DragonOutfit, achievements: [AchievementProgress]) {
        self.clothing = clothing

        let source = clothing.reward.flatMap { reward in
            achievements.first { $0.achievement.reward == reward }
        }
        status = if let source, !source.isUnlocked {
            .locked(requirement: source.achievement.requirement, progress: source.spokenProgressText)
        } else {
            outfit.wears(clothing) ? .worn : .available
        }
    }
}
