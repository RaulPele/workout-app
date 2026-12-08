//
//  TrainingTotals.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - TrainingTotals
/// Sessions, training time and volume added up over some sessions.
struct TrainingTotals: Equatable, Sendable {

    // MARK: - Properties
    var sessionCount: Int
    /// Seconds, from each session's `resolvedDuration`. Sessions without one add nothing.
    var duration: TimeInterval
    /// Kilograms lifted (reps × weight).
    var volume: Double

    static let zero = TrainingTotals(sessionCount: 0, duration: 0, volume: 0)

    // MARK: - Initializers
    init(sessionCount: Int, duration: TimeInterval, volume: Double) {
        self.sessionCount = sessionCount
        self.duration = duration
        self.volume = volume
    }

    init(sessions: some Sequence<WorkoutSession>) {
        self = sessions.reduce(into: .zero) { totals, session in
            totals.sessionCount += 1
            totals.duration += session.resolvedDuration ?? 0
            totals.volume += session.volume
        }
    }
}
