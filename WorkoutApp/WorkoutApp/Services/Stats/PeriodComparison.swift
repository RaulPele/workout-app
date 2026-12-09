//
//  PeriodComparison.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - PeriodComparison
/// The current week or month so far against the previous one up to the same point, for
/// Progress's "+8% vs last week" and "+5% vs last month".
///
/// For weeks it holds the same numbers as `WeekComparison`. For months, on the 9th it compares
/// the 1st–9th of this month with the 1st–9th of last month; when last month is shorter (on
/// 31 March, say) it counts all of last month.
struct PeriodComparison: Equatable, Sendable {

    // MARK: - Properties
    let bucket: StatsRange.Bucket
    /// The current week or month from its start to the end of today.
    let current: TrainingTotals
    /// The previous week or month from its start to the end of the same day.
    let previous: TrainingTotals
    let previousInterval: DateInterval

    // MARK: - Changes
    /// e.g. 0.08 for +8%. `nil` when the previous period had no volume to compare with.
    var volumeChangeRatio: Double? {
        guard previous.volume > 0 else { return nil }
        return current.volume / previous.volume - 1
    }
}
