//
//  WorkoutCompleteContent.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - WorkoutCompleteContent
/// What Workout complete says about the workouts that just came in.
struct WorkoutCompleteContent {

    // MARK: - Properties
    let session: WorkoutSession
    /// "Push Day, done."
    let title: String
    /// "Finished just now", or when it finished.
    let message: String
    /// "Also finished: 2 more workouts"
    let othersText: String?
    /// "Your egg hatched!"
    let growthText: String?
    /// Duration, sets and volume, without the ones it doesn't have.
    let stats: [StatItem]
    /// `nil` when the streak has ended since.
    let streak: WorkoutCompleteStreak?
    let newBests: [NewBest]
    let achievements: [AchievementItem]
    /// The card to share, about `session` alone.
    let shareCard: ShareCardContent?

    let dragon: Dragon
    let previousStage: DragonStage
    /// What he does about it. Growing is enough on its own.
    let move: DragonReaction.Move?

    /// A workout that ended less than this long ago counts as just finished.
    private static let justNow: TimeInterval = 10 * 60

    // MARK: - Initializers
    init(news: WorkoutNews, stats: WorkoutStats, state: DragonState) {
        let calendar = stats.calendar
        session = news.session
        title = "\(news.session.workoutTemplate.name), done."
        message = Self.message(for: news.session, now: news.date, calendar: calendar)
        othersText = news.otherSessionCount > 0
            ? "Also finished: \(news.otherSessionCount.formatted()) more \(news.otherSessionCount == 1 ? "workout" : "workouts")"
            : nil
        self.stats = [
            news.session.resolvedDuration.map { StatItem(label: "Duration", value: $0.clockFormatted) },
            StatItem(label: "Sets", value: news.session.setsText),
            news.session.volume > 0 ? StatItem(label: "Volume", value: news.session.volume.volumeFormatted) : nil
        ].compactMap(\.self)
        streak = news.streakLength.map {
            WorkoutCompleteStreak(length: $0, heatBefore: news.heatBefore, heat: news.heat)
        }
        newBests = news.newBests
        achievements = news.achievements.map { AchievementItem(progress: $0, now: news.date, calendar: calendar) }
        shareCard = ShareCardContent(session: news.session, stats: stats, outfit: state.outfit)

        // By the body he has: the champion has no art yet, so nobody would see him grow.
        let hasGrown = news.stage.drawn != news.stageBefore.drawn
        growthText = hasGrown ? Self.growthText(for: news.stage.drawn) : nil
        dragon = Dragon(
            stage: news.stage,
            heat: news.heat,
            outfit: state.outfit.limited(to: stats.unlockedRewards())
        )
        previousStage = news.stageBefore.drawn
        if hasGrown {
            move = nil
        } else {
            move = news.achievements.isEmpty && news.newBests.isEmpty ? .fireball : .flight
        }
    }

    // MARK: - Private Methods
    private static func message(for session: WorkoutSession, now: Date, calendar: Calendar) -> String {
        let end = session.sortDate
        guard now.timeIntervalSince(end) >= justNow else { return "Finished just now" }

        let style = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
        let time = end.formatted(style.hour().minute())
        if calendar.isDate(end, inSameDayAs: now) {
            return "Finished today at \(time)"
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(end, inSameDayAs: yesterday) {
            return "Finished yesterday at \(time)"
        }
        return "Finished on \(end.formatted(style.weekday(.wide).day().month(.wide))) at \(time)"
    }

    private static func growthText(for stage: DragonStage) -> String {
        stage == .hatchling ? "Your egg hatched!" : "Your dragon grew up!"
    }
}

// MARK: - WorkoutCompleteStreak
/// The streak card: how long it is now, and how much hotter the workout made it burn.
struct WorkoutCompleteStreak: Equatable {

    // MARK: - Properties
    let length: Int
    let heatBefore: StreakHeat
    let heat: StreakHeat

    // MARK: - Computed Properties
    private var isHotter: Bool {
        heat.value > heatBefore.value
    }

    /// "Streak: 13 days"
    var title: String {
        "Streak: \(length.formatted()) \(length == 1 ? "day" : "days")"
    }

    /// "Heat 66 → 70", or "Heat 70" after a second workout on the same day.
    var heatText: String {
        isHotter ? "Heat \(heatBefore.value) → \(heat.value)" : "Heat \(heat.value)"
    }

    /// "Heart heat up from 66 to 70".
    var spokenHeat: String {
        isHotter ? "Heart heat up from \(heatBefore.value) to \(heat.value)" : "Heart heat \(heat.value) of 100"
    }
}
