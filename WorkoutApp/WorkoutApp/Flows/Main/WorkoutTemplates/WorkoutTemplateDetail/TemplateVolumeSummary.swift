//
//  TemplateVolumeSummary.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import Foundation

// MARK: - TemplateVolumeSummary
/// What Workout detail's "Volume per session" card shows: the latest session's volume in large
/// type, how it moved across the last sessions, and a line through them.
struct TemplateVolumeSummary: Equatable {

    // MARK: - Properties
    /// How many sessions the line goes back.
    static let sessionLimit = 8

    /// Kilograms lifted in each of the latest sessions, oldest first; at most `sessionLimit`.
    /// Empty when the workout has never been done.
    let volumes: [Double]
    /// "Last 8 sessions", "3 sessions", "1 session"; `nil` with none.
    let subtitle: String?
    /// The latest session's volume: "6,4 t".
    let latestValueText: String?
    /// "Last session, 6.4 tonnes".
    let latestAccessibilityLabel: String?
    /// "+14% over 8 sessions", from the first session on the line to the latest.
    let change: StatChange?
    /// Under the line's ends: the first session on it and the latest, "Tue 6 Oct" and "Today".
    let firstDayText: String?
    let latestDayText: String?
    /// "Volume over the last 8 sessions".
    let trendAccessibilityLabel: String?
    /// "From 5.6 tonnes on Tuesday 6 October to 6.4 tonnes today".
    let trendAccessibilityValue: String?
    /// In the line's place while there's no line to draw.
    let message: String?

    /// A line needs two sessions.
    var showsTrend: Bool {
        volumes.count >= 2
    }

    // MARK: - Initializers
    /// `sessions` are the workout's sessions, oldest first (`WorkoutStats.sessions(ofTemplateID:)`).
    init(sessions: [WorkoutSession], now: Date, calendar: Calendar) {
        let shown = Array(sessions.suffix(Self.sessionLimit))
        volumes = shown.map(\.volume)

        guard let first = shown.first, let latest = shown.last else {
            subtitle = nil
            latestValueText = nil
            latestAccessibilityLabel = nil
            change = nil
            firstDayText = nil
            latestDayText = nil
            trendAccessibilityLabel = nil
            trendAccessibilityValue = nil
            message = "No sessions yet. After you finish it, each session's volume shows up here."
            return
        }

        let count = shown.count
        let countText = "\(count) \(count == 1 ? "session" : "sessions")"
        let isPartial = count < sessions.count
        subtitle = isPartial ? "Last \(countText)" : countText
        latestValueText = latest.volume.volumeCompactFormatted
        latestAccessibilityLabel = "Last session, \(latest.volume.volumeSpokenFormatted)"
        change = count >= 2 ? StatChange(volumeFrom: first.volume, to: latest.volume, sessionCount: count) : nil

        let firstDay = LastDoneLabel(date: first.sortDate, now: now, calendar: calendar)
        let latestDay = LastDoneLabel(date: latest.sortDate, now: now, calendar: calendar)
        firstDayText = firstDay.text
        latestDayText = latestDay.text
        trendAccessibilityLabel = "Volume over \(isPartial ? "the last " : "")\(countText)"
        trendAccessibilityValue = "From \(first.volume.volumeSpokenFormatted) \(Self.dayPhrase(firstDay)) "
            + "to \(latest.volume.volumeSpokenFormatted) \(Self.dayPhrase(latestDay))"
        message = count >= 2 ? nil : "Your trend starts after the next session."
    }

    // MARK: - Private Methods
    /// "today", "yesterday", "on Friday 4 December".
    private static func dayPhrase(_ label: LastDoneLabel) -> String {
        guard let spokenDay = label.spokenDay else { return label.text }
        return spokenDay == "today" || spokenDay == "yesterday" ? spokenDay : "on \(spokenDay)"
    }
}
