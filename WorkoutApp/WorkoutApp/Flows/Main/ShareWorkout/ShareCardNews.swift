//
//  ShareCardNews.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - ShareCardNews
/// The one thing a card celebrates.
struct ShareCardNews: Equatable {

    // MARK: - Properties
    /// An SF Symbol.
    let systemImage: String
    /// "New best", "New achievement", "My egg hatched".
    let label: String
    /// "Bench Press", "Heavy Haul". `nil` when the label says it all.
    var title: String?
    /// The set of a new best, "82.5 kg × 5", or what it took to grow up, "100 workouts".
    var detail: String?

    // MARK: - Computed Properties
    /// "New best: Bench Press, 82.5 kg × 5"
    var text: String {
        guard let title else { return label }
        return "\(label): \([title, detail].compactMap(\.self).joined(separator: ", "))"
    }

    // MARK: - News
    static func growth(to stage: DragonStage) -> ShareCardNews {
        guard stage != .hatchling else {
            return ShareCardNews(systemImage: "arrow.up", label: "My egg hatched")
        }
        return ShareCardNews(
            systemImage: "arrow.up",
            label: "My dragon grew up",
            detail: "\(stage.requiredWorkouts.formatted()) workouts"
        )
    }

    static func newBest(_ newBest: NewBest) -> ShareCardNews {
        ShareCardNews(
            systemImage: "trophy.fill",
            label: "New best",
            title: newBest.definition.name,
            detail: "\(newBest.performedSet.weight.kilogramsFormatted) × \(newBest.performedSet.reps)"
        )
    }

    static func achievement(_ achievement: Achievement) -> ShareCardNews {
        ShareCardNews(systemImage: achievement.systemImage, label: "New achievement", title: achievement.title)
    }
}
