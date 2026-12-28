//
//  ShareCardStyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import Foundation

// MARK: - ShareCardStyle
/// The looks a workout's card comes in, in the order people swipe through them.
enum ShareCardStyle: String, CaseIterable, Identifiable, Sendable {
    /// The dragon large on a dark background.
    case poster
    /// What was lifted in huge numbers, and the dragon breathing fire under it.
    case fireball
    /// A trading card with the dragon in front of a volcano.
    case collectorCard

    // MARK: - Properties
    var id: Self { self }

    var title: String {
        switch self {
        case .poster: "Poster"
        case .fireball: "Fireball"
        case .collectorCard: "Collector card"
        }
    }

    // MARK: - Public Methods
    /// The Fireball always gets its fireball. On the others he does what fits the workout.
    func pose(for content: ShareCardContent) -> DragonPose {
        switch self {
        case .poster, .collectorCard: content.pose
        case .fireball: .fireball
        }
    }
}
