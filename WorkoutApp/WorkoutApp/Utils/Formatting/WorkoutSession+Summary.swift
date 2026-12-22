//
//  WorkoutSession+Summary.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Foundation

extension WorkoutSession {

    /// A session saved with nothing logged doesn't count towards the streak, the dragon or the
    /// achievements, and there's nothing in it to celebrate.
    var hasLoggedSets: Bool {
        performedExercises.contains { !$0.sets.isEmpty }
    }

    /// Number of sets actually logged.
    var completedSetCount: Int {
        performedExercises.reduce(0) { $0 + $1.sets.count }
    }

    /// Number of sets the template asked for.
    var plannedSetCount: Int {
        workoutTemplate.totalSets
    }

    /// "18" when every planned set was logged, "17/18" when the session stopped short.
    var setsText: String {
        completedSetCount < plannedSetCount ? "\(completedSetCount)/\(plannedSetCount)" : "\(completedSetCount)"
    }

    /// Total weight lifted (reps × weight) in kilograms.
    var volume: Double {
        performedExercises.reduce(0) { $0 + $1.volume }
    }

    /// Stored duration, or the time between start and end when it's missing.
    var resolvedDuration: TimeInterval? {
        if let duration {
            return duration
        }
        guard let startDate, let endDate else { return nil }
        return endDate.timeIntervalSince(startDate)
    }

    /// The date used to sort and group sessions.
    var sortDate: Date {
        endDate ?? startDate ?? .distantPast
    }
}

extension PerformedExercise {

    /// Weight lifted in this exercise (reps × weight) in kilograms.
    var volume: Double {
        sets.reduce(0) { $0 + Double($1.reps) * $1.weight }
    }
}
