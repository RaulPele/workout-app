//
//  YourDragonContent.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - YourDragonContent
/// Everything the "Your dragon" screen shows, worked out from the sessions and what he wears.
struct YourDragonContent: Equatable {

    // MARK: - Properties
    let dragon: Dragon
    /// Current streak, longest streak and workouts.
    let stats: [StatItem]
    let calendar: TrainingCalendar
    let growth: DragonGrowth
    let wardrobe: [WardrobeItem]

    // MARK: - Computed Properties
    /// "Burning gold · heat 66".
    var moodText: String {
        "\(dragon.moodText) · heat \(dragon.heat.value)"
    }

    // MARK: - Initializers
    init(stats: WorkoutStats, state: DragonState) {
        let dragon = Dragon(stats: stats, state: state)
        let streak = stats.trainingStreak()
        let achievements = stats.achievements()

        self.dragon = dragon
        self.stats = [
            StatItem(label: "Current streak", value: Self.dayText(streak.current?.length)),
            StatItem(label: "Longest streak", value: Self.dayText(streak.longest?.length)),
            StatItem(label: "Workouts", value: stats.loggedWorkoutCount.formatted())
        ]
        calendar = TrainingCalendar(stats: stats)
        growth = DragonGrowth(workoutCount: stats.loggedWorkoutCount)
        wardrobe = DragonClothing.allCases.map {
            WardrobeItem(clothing: $0, outfit: dragon.outfit, achievements: achievements)
        }
    }

    // MARK: - Private Methods
    private static func dayText(_ length: Int?) -> String {
        let days = length ?? 0
        return days == 1 ? "1 day" : "\(days.formatted()) days"
    }
}
