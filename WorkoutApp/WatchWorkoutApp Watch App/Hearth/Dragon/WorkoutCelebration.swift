//
//  WorkoutCelebration.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 23.12.2026.
//

// MARK: - WorkoutCelebration
/// What a finished workout did for the streak, and the dragon who cheers for it.
struct WorkoutCelebration: Equatable {

    // MARK: - Properties
    /// The streak's length with this workout.
    let streakDay: Int
    let stage: DragonStage

    // MARK: - Computed Properties
    var streakText: String {
        "Day \(streakDay.formatted()) of your streak"
    }

    var shortStreakText: String {
        "\(streakDay.formatted())-day streak"
    }

    /// The egg has hatched by the time there's a workout to cheer for.
    var imageName: String {
        stage.drawn == .young ? "Dragon/young-cheering" : "Dragon/hatchling-cheering"
    }
}
