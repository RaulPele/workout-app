//
//  HomeContent.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - HomeContent
/// What Home shows under its header.
enum HomeContent: Equatable {
    /// Sessions or workouts are still loading.
    case loading
    /// The sessions couldn't be loaded.
    case loadError(message: String)
    /// No workouts and no sessions: build a workout first.
    case noWorkouts
    /// Workouts but no session yet: start one on the Watch.
    case noSessions
    /// At least one session ever: the streak card and the "This week" card. `offersNewWorkout`
    /// when there are no workouts left to start on the Watch.
    case week(HomeWeekSummary, streak: HomeStreakSummary, dragon: Dragon, offersNewWorkout: Bool)

    // MARK: - Initializers
    /// - Parameters:
    ///   - stats: `nil` until the first stats arrive.
    ///   - dragonState: what the dragon wears.
    ///   - workoutCount: `nil` until the workouts have loaded, or when they couldn't be.
    ///   - workoutsFailedToLoad: the workouts couldn't be loaded, so their count is unknown.
    init(
        stats: WorkoutStats?,
        dragonState: DragonState,
        workoutCount: Int?,
        workoutsFailedToLoad: Bool,
        loadErrorMessage: String?
    ) {
        guard let stats else {
            self = loadErrorMessage.map { .loadError(message: $0) } ?? .loading
            return
        }

        if stats.sessions.isEmpty {
            if let workoutCount {
                self = workoutCount == 0 ? .noWorkouts : .noSessions
            } else {
                // Without the workouts' count, point to the Watch rather than offer a first workout.
                self = workoutsFailedToLoad ? .noSessions : .loading
            }
        } else {
            let streak = stats.trainingStreak()
            self = .week(
                HomeWeekSummary(comparison: stats.weekComparison(), now: stats.now, calendar: stats.calendar),
                streak: HomeStreakSummary(streak: streak, heat: StreakHeat(streak: streak), calendar: stats.calendar),
                dragon: Dragon(stats: stats, state: dragonState),
                offersNewWorkout: workoutCount == 0
            )
        }
    }
}
