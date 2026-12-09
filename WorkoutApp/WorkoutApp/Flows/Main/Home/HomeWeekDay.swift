//
//  HomeWeekDay.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - HomeWeekDay
/// One day's bar on Home's "This week" card: the volume lifted that day.
struct HomeWeekDay: Identifiable, Equatable {

    // MARK: - Properties
    /// The start of the day.
    let id: Date
    /// The label under the bar: "M", "T", "W".
    let label: String
    /// "Monday".
    let name: String
    let sessionCount: Int
    /// The bar's height against the heaviest day this week, from 0 to 1. A day with sessions but
    /// no weight lifted (bodyweight only) still gets a stub.
    let fraction: Double
    let isToday: Bool
    /// Later this week.
    let isUpcoming: Bool
    /// "6.2 tonnes", "Rest day", "Still to come".
    let accessibilityValue: String

    var hasBar: Bool {
        sessionCount > 0
    }

    // MARK: - Initializers
    /// - Parameter heaviestVolume: the most volume lifted on any day this week.
    init(period: PeriodTotals, heaviestVolume: Double, now: Date, calendar: Calendar) {
        let start = period.interval.start
        let totals = period.totals

        id = start
        label = start.formatted(Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).weekday(.narrow))
        name = start.formatted(Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).weekday(.wide))
        sessionCount = totals.sessionCount
        fraction = heaviestVolume > 0 ? min(1, totals.volume / heaviestVolume) : 0
        isToday = calendar.isDate(start, inSameDayAs: now)
        isUpcoming = start > now

        if totals.sessionCount > 0 {
            let workouts = totals.sessionCount == 1 ? "1 workout" : "\(totals.sessionCount) workouts"
            accessibilityValue = totals.volume > 0
                ? "\(totals.volume.volumeSpokenFormatted), \(workouts)"
                : workouts
        } else if isUpcoming {
            accessibilityValue = "Still to come"
        } else if isToday {
            accessibilityValue = "No workout yet"
        } else {
            accessibilityValue = "Rest day"
        }
    }
}
