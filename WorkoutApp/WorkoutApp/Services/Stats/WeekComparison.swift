//
//  WeekComparison.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - WeekComparison
/// This week so far against last week up to the same weekday, plus a bar per day of this week.
///
/// On a Wednesday, `thisWeek` covers this Monday until now and `lastWeek` covers last Monday to
/// the end of last Wednesday, not the whole of last week. Weeks start on the calendar's first
/// weekday.
struct WeekComparison: Equatable, Sendable {

    // MARK: - Properties
    /// The whole current week.
    let week: DateInterval
    /// Last week from its start to the end of the same weekday as today.
    let lastWeekToDate: DateInterval
    /// This week from its start to the end of today.
    let thisWeek: TrainingTotals
    let lastWeek: TrainingTotals
    /// Every day of this week, first weekday first. Days still to come have zero totals.
    let days: [PeriodTotals]

    // MARK: - Changes
    /// e.g. +1 workout.
    var sessionCountChange: Int {
        thisWeek.sessionCount - lastWeek.sessionCount
    }

    /// e.g. +19 min, in seconds.
    var durationChange: TimeInterval {
        thisWeek.duration - lastWeek.duration
    }

    /// e.g. +840 kg.
    var volumeChange: Double {
        thisWeek.volume - lastWeek.volume
    }

    /// e.g. 0.06 for +6%. `nil` when last week had no volume to compare with.
    var volumeChangeRatio: Double? {
        guard lastWeek.volume > 0 else { return nil }
        return thisWeek.volume / lastWeek.volume - 1
    }
}
