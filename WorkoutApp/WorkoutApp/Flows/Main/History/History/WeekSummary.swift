//
//  WeekSummary.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Foundation

// MARK: - WeekSummary
/// Totals for one week of sessions, shown beside the week's heading: "5 sessions · 4h 22m".
struct WeekSummary: Equatable {
    let sessionCount: Int
    /// Nil when no session in the week has a known duration.
    let totalDuration: TimeInterval?

    init(sessions: [WorkoutSession]) {
        sessionCount = sessions.count
        let durations = sessions.compactMap(\.resolvedDuration)
        totalDuration = durations.isEmpty ? nil : durations.reduce(0, +)
    }

    /// "5 sessions · 4h 22m", or just "1 session" when no duration is known.
    var text: String {
        let count = "\(sessionCount) \(sessionCount == 1 ? "session" : "sessions")"
        guard let totalDuration else { return count }
        return "\(count) · \(totalDuration.durationCompactFormatted)"
    }
}
