//
//  WorkoutNews.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - WorkoutNews
/// What sessions that just came in changed: the stats with them against the stats without them.
/// Workout complete shows it.
struct WorkoutNews: Identifiable, Sendable {

    // MARK: - Properties
    /// The newest of them.
    let session: WorkoutSession
    /// The others.
    let otherSessionCount: Int
    /// The exercises that got a PR, the biggest gain first.
    let newBests: [NewBest]
    /// The achievements they unlocked, in the list's order.
    let achievements: [AchievementProgress]
    /// The current streak in days, or `nil` when it has already ended.
    let streakLength: Int?
    let heatBefore: StreakHeat
    let heat: StreakHeat
    let stageBefore: DragonStage
    let stage: DragonStage
    /// The moment the news was worked out.
    let date: Date

    var id: UUID { session.id }

    // MARK: - Initializers
    /// `nil` when none of `sessionIDs` is in `stats` with a logged set: a workout without one
    /// counts for nothing here, so there's nothing to celebrate.
    init?(sessionIDs: Set<UUID>, stats: WorkoutStats) {
        let newSessions = stats.sessions.filter { sessionIDs.contains($0.id) && $0.hasLoggedSets }
        guard let newest = newSessions.last else { return nil }

        let before = WorkoutStats(
            sessions: stats.sessions.filter { !sessionIDs.contains($0.id) },
            now: stats.now,
            calendar: stats.calendar
        )
        let earlierAchievements = Set(before.achievements().filter(\.isUnlocked).map(\.achievement))

        session = newest
        otherSessionCount = newSessions.count - 1
        newBests = stats.exerciseHistories
            .compactMap { history in
                history.records.last { sessionIDs.contains($0.sessionID) && $0.isPR }.flatMap(NewBest.init)
            }
            .sorted { ($0.gain, $1.definition.name) > ($1.gain, $0.definition.name) }
        achievements = stats.achievements().filter { $0.isUnlocked && !earlierAchievements.contains($0.achievement) }
        streakLength = stats.trainingStreak().current?.length
        heatBefore = before.streakHeat()
        heat = stats.streakHeat()
        stageBefore = before.dragonStage
        stage = stats.dragonStage
        date = stats.now
    }
}
