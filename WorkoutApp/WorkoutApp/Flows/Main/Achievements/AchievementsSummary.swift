//
//  AchievementsSummary.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - AchievementsSummary
/// Every achievement in the order the Account card and the list show them.
struct AchievementsSummary: Equatable, Sendable {

    // MARK: - Properties
    /// Newest first. When one workout unlocked several, the harder one leads.
    let unlocked: [AchievementItem]
    /// Closest to its target first.
    let locked: [AchievementItem]

    // MARK: - Computed Properties
    var totalCount: Int {
        unlocked.count + locked.count
    }

    /// "7 of 12 unlocked".
    var countText: String {
        "\(unlocked.count) of \(totalCount) unlocked"
    }

    /// The Account card's four badges: the latest unlocked, then the closest locked ones while
    /// there are fewer than four.
    var highlights: [AchievementItem] {
        Array((unlocked + locked).prefix(4))
    }

    // MARK: - Initializers
    init(stats: WorkoutStats) {
        let progress = stats.achievements()
        func items(_ progress: some Sequence<AchievementProgress>) -> [AchievementItem] {
            progress.map { AchievementItem(progress: $0, now: stats.now, calendar: stats.calendar) }
        }

        // `achievements()` goes from easy to hard and sorting keeps that order between equals.
        unlocked = items(
            progress.reversed()
                .filter(\.isUnlocked)
                .sorted { ($0.unlock?.date ?? .distantPast) > ($1.unlock?.date ?? .distantPast) }
        )
        locked = items(
            progress
                .filter { !$0.isUnlocked }
                .sorted { $0.fraction > $1.fraction }
        )
    }
}

// MARK: - Previews
extension AchievementsSummary {

    /// The achievements after `weeks` of sample history ending on Tuesday 22 December 2026.
    static func preview(weeks: Int) -> AchievementsSummary {
        let now = Date(timeIntervalSince1970: 1_797_951_600)
        return AchievementsSummary(stats: WorkoutStats(sessions: SampleHistory(weeks: weeks, now: now).sessions, now: now))
    }
}
