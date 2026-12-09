//
//  HomeWeekSummary.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - HomeWeekSummary
/// What Home's "This week" card shows: workouts, time and volume so far, each with its change
/// against last week up to the same weekday, and a bar per day of the week. From
/// `WorkoutStats.weekComparison()`.
struct HomeWeekSummary: Equatable {

    // MARK: - Properties
    /// Workouts, Time, Volume.
    let stats: [HomeWeekStat]
    /// Every day of this week, first weekday first.
    let days: [HomeWeekDay]
    /// At least one workout this week so far.
    let hasWorkouts: Bool

    // MARK: - Computed Properties
    /// Any of the numbers has a change to show; otherwise the card drops "Change vs last week".
    var hasChanges: Bool {
        stats.contains { $0.change != nil }
    }

    /// e.g. "Volume per day this week. Trained Monday, Tuesday and Thursday. Tuesday was the
    /// heaviest day."
    var daysAccessibilityLabel: String {
        let trained = days.filter(\.hasBar)
        guard !trained.isEmpty else { return "Volume per day this week. No workouts yet." }

        let names = trained.map(\.name).formatted(.list(type: .and))
        var label = "Volume per day this week. Trained \(names)."
        if trained.count > 1, let heaviest = trained.max(by: { $0.fraction < $1.fraction }), heaviest.fraction > 0 {
            label += " \(heaviest.name) was the heaviest day."
        }
        return label
    }

    // MARK: - Initializers
    init(comparison: WeekComparison, now: Date, calendar: Calendar) {
        let thisWeek = comparison.thisWeek
        let heaviestVolume = comparison.days.map(\.totals.volume).max() ?? 0

        stats = [
            HomeWeekStat(
                label: "Workouts",
                value: thisWeek.sessionCount.formatted(),
                accessibilityValue: thisWeek.sessionCount.formatted(),
                change: .workouts(comparison)
            ),
            HomeWeekStat(
                label: "Time",
                value: thisWeek.duration.durationCompactFormatted,
                accessibilityValue: Duration.seconds(thisWeek.duration).formatted(.units(allowed: [.hours, .minutes], width: .wide)),
                change: .time(comparison)
            ),
            HomeWeekStat(
                label: "Volume",
                value: thisWeek.volume.volumeCompactFormatted,
                accessibilityValue: thisWeek.volume.volumeSpokenFormatted,
                change: .volume(comparison)
            )
        ]
        days = comparison.days.map { day in
            HomeWeekDay(period: day, heaviestVolume: heaviestVolume, now: now, calendar: calendar)
        }
        hasWorkouts = thisWeek.sessionCount > 0
    }
}
