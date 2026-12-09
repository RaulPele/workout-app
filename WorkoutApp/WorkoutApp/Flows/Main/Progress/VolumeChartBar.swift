//
//  VolumeChartBar.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - VolumeChartBar
/// One bar of Progress's volume chart: a week or a month, in tonnes.
struct VolumeChartBar: Identifiable, Equatable {

    // MARK: - Properties
    /// The start of the week or month.
    let id: Date
    /// The chart's category for this bar, unique within a chart.
    let key: String
    /// Its label under the chart: "19 Oct" or "This wk" for weeks, "Oct" for months.
    let label: String
    /// 0 for the current week or month, 1 for the one before, and so on.
    let offsetFromCurrent: Int
    let tonnes: Double
    /// "Week of 19 Oct", "This week", "October 2026".
    let accessibilityLabel: String
    /// "29.3 tonnes", "850 kilograms", "Nothing lifted".
    let accessibilityValue: String

    var isCurrent: Bool {
        offsetFromCurrent == 0
    }

    // MARK: - Initializers
    init(period: PeriodTotals, offsetFromCurrent: Int, bucket: StatsRange.Bucket) {
        let start = period.interval.start
        let volume = period.totals.volume

        id = start
        key = start.formatted(.iso8601)
        self.offsetFromCurrent = offsetFromCurrent
        tonnes = volume / 1000
        accessibilityValue = Self.spokenVolume(volume)

        switch bucket {
        case .week:
            let day = start.formatted(.dateTime.day().month(.abbreviated))
            label = offsetFromCurrent == 0 ? "This wk" : day
            accessibilityLabel = offsetFromCurrent == 0 ? "This week" : "Week of \(start.formatted(.dateTime.day().month(.wide)))"
        case .month:
            label = start.formatted(.dateTime.month(.abbreviated))
            accessibilityLabel = offsetFromCurrent == 0 ? "This month" : start.formatted(.dateTime.month(.wide).year())
        }
    }

    // MARK: - Public Methods
    /// A volume as VoiceOver should say it: "29.3 tonnes", "850 kilograms".
    static func spokenVolume(_ volume: Double) -> String {
        guard volume > 0 else { return "Nothing lifted" }
        guard volume >= 1000 else {
            return "\(volume.rounded().formatted(.number.precision(.fractionLength(0)))) kilograms"
        }
        return "\((volume / 1000).formatted(.number.precision(.fractionLength(0...1)))) tonnes"
    }
}
