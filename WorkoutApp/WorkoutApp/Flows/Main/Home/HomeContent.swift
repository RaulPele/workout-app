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
    /// Workouts but no session yet: start one. `upNext` is `nil` when the workouts couldn't be loaded.
    case noSessions(upNext: Workout?)
    /// At least one session ever: the streak card, the "This week" card and the workout to do next.
    /// `offersNewWorkout` when there are no workouts left to start.
    case week(HomeWeekSummary, streak: HomeStreakSummary, dragon: Dragon, upNext: Workout?, offersNewWorkout: Bool)

    // MARK: - Computed Properties
    /// The workout Start starts.
    var upNext: Workout? {
        switch self {
        case .noSessions(let upNext), .week(_, _, _, let upNext, _): upNext
        case .loading, .loadError, .noWorkouts: nil
        }
    }

    // MARK: - Initializers
    /// - Parameters:
    ///   - stats: `nil` until the first stats arrive.
    ///   - dragonState: what the dragon wears.
    ///   - workouts: `nil` until they have loaded, or when they couldn't be.
    ///   - workoutsFailedToLoad: the workouts couldn't be loaded, so nobody knows whether there are any.
    init(
        stats: WorkoutStats?,
        dragonState: DragonState,
        workouts: [Workout]?,
        workoutsFailedToLoad: Bool,
        loadErrorMessage: String?
    ) {
        guard let stats else {
            self = loadErrorMessage.map { .loadError(message: $0) } ?? .loading
            return
        }

        if stats.sessions.isEmpty {
            if let workouts {
                self = workouts.isEmpty ? .noWorkouts : .noSessions(upNext: Self.upNext(in: workouts, stats: stats))
            } else {
                // There may well be workouts, so don't offer to build a first one.
                self = workoutsFailedToLoad ? .noSessions(upNext: nil) : .loading
            }
        } else {
            let streak = stats.trainingStreak()
            self = .week(
                HomeWeekSummary(comparison: stats.weekComparison(), now: stats.now, calendar: stats.calendar),
                streak: HomeStreakSummary(streak: streak, heat: StreakHeat(streak: streak), calendar: stats.calendar),
                dragon: Dragon(stats: stats, state: dragonState),
                upNext: workouts.flatMap { Self.upNext(in: $0, stats: stats) },
                offersNewWorkout: workouts?.isEmpty == true
            )
        }
    }

    // MARK: - Private Methods
    /// The workout done longest ago. One that was never done comes before all of those, and the first of the
    /// list before the others that weren't.
    private static func upNext(in workouts: [Workout], stats: WorkoutStats) -> Workout? {
        workouts
            .filter { !$0.exercises.isEmpty }
            .enumerated()
            .min { lhs, rhs in
                let lhsDate = stats.lastDone(templateID: lhs.element.id) ?? .distantPast
                let rhsDate = stats.lastDone(templateID: rhs.element.id) ?? .distantPast
                return (lhsDate, lhs.offset) < (rhsDate, rhs.offset)
            }?
            .element
    }
}
