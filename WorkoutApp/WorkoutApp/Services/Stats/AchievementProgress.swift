//
//  AchievementProgress.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - AchievementProgress
/// Where one achievement stands.
struct AchievementProgress: Identifiable, Equatable, Sendable {

    // MARK: - Unlock
    /// The workout that earned it.
    struct Unlock: Equatable, Sendable {
        /// The session's end, or its start when it has no end.
        let date: Date
        let sessionID: UUID
    }

    // MARK: - Properties
    let achievement: Achievement
    /// In the target's unit. At least the target once it's unlocked.
    let value: Double
    /// `nil` while it's locked.
    let unlock: Unlock?

    var id: Achievement { achievement }

    // MARK: - Computed Properties
    var isUnlocked: Bool {
        unlock != nil
    }

    /// 0–1, for the bar.
    var fraction: Double {
        min(1, max(0, value / achievement.target))
    }
}
