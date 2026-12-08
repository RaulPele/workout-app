//
//  StatsRange.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - StatsRange
/// The ranges on Progress. The week ranges chart weekly bars, the longer ones monthly bars.
enum StatsRange: String, CaseIterable, Identifiable, Sendable {
    case fourWeeks
    case eightWeeks
    case sixMonths
    case oneYear

    // MARK: - Bucket
    enum Bucket: Sendable {
        case week
        case month
    }

    // MARK: - Properties
    var id: Self { self }

    /// "4 weeks", "8 weeks", "6 months", "1 year".
    var title: String {
        switch self {
        case .fourWeeks: "4 weeks"
        case .eightWeeks: "8 weeks"
        case .sixMonths: "6 months"
        case .oneYear: "1 year"
        }
    }

    var bucket: Bucket {
        switch self {
        case .fourWeeks, .eightWeeks: .week
        case .sixMonths, .oneYear: .month
        }
    }

    /// How many bars the chart has, the current week or month included.
    var bucketCount: Int {
        switch self {
        case .fourWeeks: 4
        case .eightWeeks: 8
        case .sixMonths: 6
        case .oneYear: 12
        }
    }

    // MARK: - Interval
    /// From the start of the oldest bar's week or month to the end of the current one.
    func interval(now: Date, calendar: Calendar) -> DateInterval {
        let component: Calendar.Component = bucket == .week ? .weekOfYear : .month
        guard let current = calendar.dateInterval(of: component, for: now),
              let start = calendar.date(byAdding: component, value: -(bucketCount - 1), to: current.start) else {
            return DateInterval(start: now, duration: 0)
        }
        return DateInterval(start: start, end: current.end)
    }
}
