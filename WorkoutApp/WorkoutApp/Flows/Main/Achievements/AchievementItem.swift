//
//  AchievementItem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - AchievementItem
/// One achievement as the Account card and the list show it.
struct AchievementItem: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    let achievement: Achievement
    let isUnlocked: Bool
    /// 0–1, for a locked one's bar.
    let fraction: Double
    /// "22 Sep" once it's unlocked, with the year when that isn't this one; "7 of 10" before.
    let statusText: String
    /// "Unlocked 22 September", or "7 of 10".
    let spokenStatus: String

    var id: Achievement { achievement }

    // MARK: - Computed Properties
    /// "Unlocks the cap", or "Unlocked the cap".
    var rewardText: String? {
        achievement.reward.map { "\(isUnlocked ? "Unlocked" : "Unlocks") the \($0.title.lowercased())" }
    }

    /// "Warmed Up. Finish 10 workouts".
    var accessibilityLabel: String {
        "\(achievement.title). \(achievement.requirement)"
    }

    /// "7 of 10. Unlocks the cap".
    var accessibilityValue: String {
        [spokenStatus, rewardText].compactMap(\.self).joined(separator: ". ")
    }

    // MARK: - Initializers
    init(progress: AchievementProgress, now: Date, calendar: Calendar) {
        achievement = progress.achievement
        isUnlocked = progress.isUnlocked
        fraction = progress.fraction

        if let date = progress.unlock?.date {
            let day = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).day()
            let isThisYear = calendar.isDate(date, equalTo: now, toGranularity: .year)
            let short = day.month(.abbreviated)
            let spoken = day.month(.wide)
            statusText = date.formatted(isThisYear ? short : short.year())
            spokenStatus = "Unlocked \(date.formatted(isThisYear ? spoken : spoken.year()))"
        } else {
            statusText = progress.progressText
            spokenStatus = progress.spokenProgressText
        }
    }
}
