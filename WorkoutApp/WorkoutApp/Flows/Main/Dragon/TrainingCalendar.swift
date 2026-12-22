//
//  TrainingCalendar.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - TrainingCalendar
/// The last four weeks, this one included, day by day: which ones had a workout.
struct TrainingCalendar: Equatable {

    // MARK: - Day
    struct Day: Identifiable, Equatable {
        /// The start of the day.
        let id: Date
        let hasWorkout: Bool
        let isToday: Bool
        /// Later this week.
        let isUpcoming: Bool
    }

    // MARK: - Week
    struct Week: Identifiable, Equatable {
        /// The start of the week.
        let id: Date
        /// The day it starts on: "30 Nov".
        let label: String
        let days: [Day]
    }

    // MARK: - Properties
    static let weekCount = 4

    /// Oldest first.
    let weeks: [Week]
    /// "M", "T", "W", in the order of the user's week.
    let weekdayLabels: [String]
    let workoutDayCount: Int
    /// The days up to today.
    let dayCount: Int
    let includesToday: Bool

    // MARK: - Computed Properties
    /// "12 of 23 days".
    var summaryText: String {
        "\(workoutDayCount) of \(dayCount) days"
    }

    /// "12 of 23 days with a workout, including today".
    var accessibilityValue: String {
        "\(summaryText) with a workout\(includesToday ? ", including today" : "")"
    }

    // MARK: - Initializers
    init(stats: WorkoutStats) {
        let calendar = stats.calendar
        let today = calendar.startOfDay(for: stats.now)
        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: stats.now) ?? DateInterval(start: today, duration: 0)
        let starts = (0..<Self.weekCount).reversed().compactMap {
            calendar.date(byAdding: .weekOfYear, value: -$0, to: thisWeek.start)
        }
        let trained = stats.trainingDays(in: DateInterval(start: starts.first ?? today, end: thisWeek.end))

        let format = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
        weeks = starts.map { start in
            let days = (0..<7).compactMap { offset -> Day? in
                guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
                let day = calendar.startOfDay(for: date)
                return Day(
                    id: day,
                    hasWorkout: trained.contains(day) && day <= today,
                    isToday: day == today,
                    isUpcoming: day > today
                )
            }
            return Week(id: start, label: start.formatted(format.day().month(.abbreviated)), days: days)
        }
        weekdayLabels = weeks.last?.days.map { $0.id.formatted(format.weekday(.narrow)) } ?? []

        let past = weeks.flatMap(\.days).filter { !$0.isUpcoming }
        dayCount = past.count
        workoutDayCount = past.count(where: \.hasWorkout)
        includesToday = past.last?.hasWorkout ?? false
    }
}
