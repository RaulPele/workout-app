//
//  HeartRateProvider.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - HeartRateProvider
/// Heart rate during a session, for Session detail's chart. Get it from
/// `dependencyContainer.heartRateProvider`.
protocol HeartRateProvider: Sendable {

    /// One sample per minute that has readings, oldest first, between the session's start and end.
    /// Empty when nothing was recorded or the session has no dates; hide the chart then.
    func heartRate(for session: WorkoutSession) async throws -> [HeartRateSample]
}

// MARK: - WorkoutSession
extension WorkoutSession {

    /// The session's start and end, working one out from `duration` when it's missing.
    /// `nil` when there isn't enough to place it.
    var activeInterval: DateInterval? {
        switch (startDate, endDate) {
        case let (start?, end?) where end > start:
            DateInterval(start: start, end: end)
        case let (start?, nil):
            duration.map { DateInterval(start: start, duration: $0) }
        case let (nil, end?):
            duration.map { DateInterval(start: end.addingTimeInterval(-$0), end: end) }
        default:
            nil
        }
    }
}
