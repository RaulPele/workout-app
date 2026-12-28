//
//  DeveloperMoment.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

#if DEBUG
import Foundation

// MARK: - DeveloperMoment
/// Something to celebrate, to replay on the Developer screen: Workout complete as it would be at
/// that point of a made-up year of training. Nothing is saved.
enum DeveloperMoment: Hashable, Identifiable {
    case hatch
    case growUp
    /// The first sync of someone with a long history: he hatches and grows up in a row.
    case hatchAndGrowUp
    /// A workout with nothing special about it, at a stage.
    case workout(DragonStage)
    case newBest(DragonStage)
    case achievement(Achievement)

    // MARK: - Properties
    static let dragonMoments: [DeveloperMoment] = [
        .hatch, .growUp, .hatchAndGrowUp,
        .workout(.hatchling), .workout(.young),
        .newBest(.hatchling), .newBest(.young)
    ]
    static let achievementMoments = Achievement.allCases.map(DeveloperMoment.achievement)

    var id: Self { self }

    var title: String {
        switch self {
        case .hatch: "Hatch"
        case .growUp: "Grow up"
        case .hatchAndGrowUp: "Hatch and grow up"
        case .workout(let stage): "Workout, \(stage.title.lowercased())"
        case .newBest(let stage): "New best, \(stage.title.lowercased())"
        case .achievement(let achievement): achievement.title
        }
    }

    // MARK: - Public Methods
    /// Everything Workout complete shows for it, or `nil` when it doesn't happen in `history`.
    func content(in history: SampleHistory) -> WorkoutCompleteContent? {
        let all = WorkoutStats(sessions: history.sessions, now: .now)
        guard let index = index(in: all) else { return nil }

        let sessions = Array(all.sessions.prefix(through: index))
        guard let last = sessions.last else { return nil }
        // Just after that workout, so the streak and the heat are the ones it had.
        let stats = WorkoutStats(sessions: sessions, now: last.sortDate.addingTimeInterval(60))
        let newSessions = self == .hatchAndGrowUp ? sessions : [last]
        guard let news = WorkoutNews(sessionIDs: Set(newSessions.map(\.id)), stats: stats) else { return nil }
        return WorkoutCompleteContent(news: news, stats: stats, state: DragonState())
    }

    // MARK: - Private Methods
    /// The workout it happens at.
    private func index(in stats: WorkoutStats) -> Int? {
        let sessions = stats.sessions
        switch self {
        case .hatch:
            return index(ofWorkout: DragonStage.hatchling.requiredWorkouts, in: sessions)
        case .growUp, .hatchAndGrowUp:
            return index(ofWorkout: DragonStage.young.requiredWorkouts, in: sessions)
        case .workout(let stage):
            let special = Self.recordSessionIDs(in: stats).union(Self.unlockSessionIDs(in: stats))
            return settledIndices(at: stage, in: sessions).first { !special.contains(sessions[$0].id) }
        case .newBest(let stage):
            let records = Self.recordSessionIDs(in: stats).subtracting(Self.unlockSessionIDs(in: stats))
            return settledIndices(at: stage, in: sessions).first { records.contains(sessions[$0].id) }
        case .achievement(let achievement):
            let unlock = stats.achievements().first { $0.achievement == achievement }?.unlock
            return sessions.firstIndex { $0.id == unlock?.sessionID }
        }
    }

    private func index(ofWorkout number: Int, in sessions: [WorkoutSession]) -> Int? {
        sessions.indices.filter { sessions[$0].hasLoggedSets }.dropFirst(number - 1).first
    }

    /// The workouts he spends at `stage`, after the one that got him there.
    private func settledIndices(at stage: DragonStage, in sessions: [WorkoutSession]) -> [Int] {
        let logged = sessions.indices.filter { sessions[$0].hasLoggedSets }
        return logged.enumerated().compactMap { offset, index in
            let count = offset + 1
            return count > stage.requiredWorkouts && DragonStage(workoutCount: count).drawn == stage ? index : nil
        }
    }

    private static func recordSessionIDs(in stats: WorkoutStats) -> Set<UUID> {
        Set(stats.exerciseHistories.flatMap(\.records).filter(\.isPR).map(\.sessionID))
    }

    private static func unlockSessionIDs(in stats: WorkoutStats) -> Set<UUID> {
        Set(stats.achievements().compactMap(\.unlock?.sessionID))
    }
}
#endif
