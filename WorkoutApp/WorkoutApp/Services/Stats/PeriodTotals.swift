//
//  PeriodTotals.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - PeriodTotals
/// Totals for one bar of a chart: a day, a week or a month.
struct PeriodTotals: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    /// The whole day, week or month, even when part of it is still to come.
    let interval: DateInterval
    let totals: TrainingTotals

    var id: Date { interval.start }
}
