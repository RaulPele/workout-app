//
//  ShareCardContent.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - ShareCardContent
/// What a card about one workout says. Everything is as it was right after the workout: the streak,
/// the records and how grown the dragon was. Only his clothes are today's.
struct ShareCardContent {

    // MARK: - Properties
    /// The app's name, as on the Home Screen.
    let appName: String
    let workoutName: String
    /// "Saturday 26 December", with the year when it's not this one.
    let dateText: String
    /// In days. `nil` for a single day, which isn't much of a streak yet.
    let streakLength: Int?
    let news: ShareCardNews?
    /// "52:14". `nil` when it wasn't recorded.
    let durationText: String?
    let setCount: Int
    /// In kilograms. `nil` when there were no weights.
    let volume: Double?
    let dragon: Dragon
    /// What he does for this workout.
    let pose: DragonPose

    // MARK: - Computed Properties
    /// "13-day streak"
    var streakText: String? {
        streakLength.map { "\($0.formatted())-day streak" }
    }

    /// Duration, sets and volume, without the ones it doesn't have.
    var stats: [StatItem] {
        [
            durationText.map { StatItem(label: "Duration", value: $0) },
            StatItem(label: "Sets", value: setCount.formatted()),
            volume.map { StatItem(label: "Volume", value: $0.volumeFormatted) }
        ].compactMap(\.self)
    }

    /// The whole card, for VoiceOver.
    var accessibilityLabel: String {
        let statTexts = stats.compactMap { stat in stat.value.map { "\(stat.label) \($0)" } }
        let parts = [workoutName, dateText, streakText, news?.text].compactMap(\.self) + statTexts
        return "Card with your dragon. \(parts.joined(separator: ". "))"
    }

    // MARK: - Initializers
    /// `nil` when there's nothing to share: the session has no logged sets or no date, or it isn't
    /// in `stats`.
    init?(
        session: WorkoutSession,
        stats: WorkoutStats,
        outfit: DragonOutfit,
        appName: String = Bundle.main.displayName
    ) {
        guard session.isShareable, let index = stats.sessions.firstIndex(where: { $0.id == session.id }) else { return nil }
        let statsThen = WorkoutStats(
            sessions: Array(stats.sessions.prefix(through: index)),
            now: session.sortDate,
            calendar: stats.calendar
        )
        guard let news = WorkoutNews(sessionIDs: [session.id], stats: statsThen) else { return nil }

        self.appName = appName
        workoutName = session.workoutTemplate.name
        dateText = Self.dateText(for: session.sortDate, now: stats.now, calendar: stats.calendar)
        streakLength = news.streakLength.flatMap { $0 > 1 ? $0 : nil }
        durationText = session.resolvedDuration?.clockFormatted
        setCount = session.completedSetCount
        volume = session.volume > 0 ? session.volume : nil
        dragon = Dragon(
            stage: news.stage,
            heat: news.heat,
            outfit: outfit.limited(to: stats.unlockedRewards())
        )

        // One piece of news to a card, the rarest first.
        if news.stage.drawn != news.stageBefore.drawn {
            self.news = .growth(to: news.stage.drawn)
            pose = .grown
        } else if let newBest = news.newBests.first {
            self.news = .newBest(newBest)
            pose = .flightWithFire
        } else if let achievement = news.achievements.first?.achievement {
            self.news = .achievement(achievement)
            pose = .flexWithFire
        } else {
            self.news = nil
            pose = .flex
        }
    }

    // MARK: - Private Methods
    private static func dateText(for date: Date, now: Date, calendar: Calendar) -> String {
        let style = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).weekday(.wide).day().month(.wide)
        return date.formatted(calendar.isDate(date, equalTo: now, toGranularity: .year) ? style : style.year())
    }
}

// MARK: - WorkoutSession
extension WorkoutSession {
    /// Without a logged set or a date there's nothing to put on a card.
    var isShareable: Bool {
        hasLoggedSets && (startDate != nil || endDate != nil)
    }
}

// MARK: - Bundle
private extension Bundle {
    var displayName: String {
        let name = object(forInfoDictionaryKey: "CFBundleDisplayName") ?? object(forInfoDictionaryKey: "CFBundleName")
        return name as? String ?? ""
    }
}
