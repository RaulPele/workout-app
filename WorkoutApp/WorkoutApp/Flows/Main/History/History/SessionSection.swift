//
//  SessionSection.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Foundation

// MARK: - SessionSection
/// One calendar week of sessions, newest first, under "This week", "Last week" or the week's
/// dates ("16 – 22 Nov"), with the week's totals.
struct SessionSection: Identifiable {
    /// The start of the week, or `nil` for sessions with no date at all.
    let id: Date?
    let title: String
    let summary: WeekSummary
    let sessions: [WorkoutSession]

    // MARK: - Grouping
    static func grouped(_ sessions: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) -> [SessionSection] {
        let sorted = sessions.sorted { $0.sortDate > $1.sortDate }
        // Grouping keeps each week's sessions in the sorted order.
        let weeks = Dictionary(grouping: sorted) { session -> Date? in
            guard session.startDate != nil || session.endDate != nil else { return nil }
            return calendar.dateInterval(of: .weekOfYear, for: session.sortDate)?.start
        }

        let dated = weeks.keys.compactMap(\.self).sorted(by: >).map { weekStart in
            SessionSection(
                id: weekStart,
                title: title(forWeekStarting: weekStart, now: now, calendar: calendar),
                sessions: weeks[weekStart] ?? []
            )
        }
        guard let undated = weeks[nil] else { return dated }
        return dated + [SessionSection(id: nil, title: "No date", sessions: undated)]
    }

    // MARK: - Private
    private init(id: Date?, title: String, sessions: [WorkoutSession]) {
        self.id = id
        self.title = title
        self.summary = WeekSummary(sessions: sessions)
        self.sessions = sessions
    }

    private static func title(forWeekStarting weekStart: Date, now: Date, calendar: Calendar) -> String {
        if let thisWeek = calendar.dateInterval(of: .weekOfYear, for: now) {
            if weekStart == thisWeek.start {
                return "This week"
            }
            if weekStart == calendar.date(byAdding: .weekOfYear, value: -1, to: thisWeek.start) {
                return "Last week"
            }
        }

        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
        let style: Date.IntervalFormatStyle = calendar.isDate(weekStart, equalTo: now, toGranularity: .year)
            ? .interval.day().month(.abbreviated)
            : .interval.day().month(.abbreviated).year()
        return (weekStart..<weekEnd).formatted(style)
    }
}
