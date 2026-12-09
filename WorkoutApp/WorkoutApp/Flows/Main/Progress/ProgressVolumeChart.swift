//
//  ProgressVolumeChart.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - ProgressVolumeChart
/// What the volume card shows for a range: a bar per week (4 and 8 weeks) or per month
/// (6 months and 1 year), oldest first and ending with the current one, the current one's volume
/// and its change against the previous one up to the same day.
struct ProgressVolumeChart: Equatable {

    // MARK: - Properties
    let range: StatsRange
    /// Oldest first; the last is the current week or month.
    let bars: [VolumeChartBar]
    let scale: VolumeChartScale
    /// The current week's or month's volume so far: "29.3 t", "850 kg".
    let currentValueText: String
    /// "This week, 29.3 tonnes".
    let currentAccessibilityLabel: String
    /// `nil` when there's nothing to compare with.
    let change: VolumeChange?

    // MARK: - Computed Properties
    var bucket: StatsRange.Bucket {
        range.bucket
    }

    /// "Weekly volume, tonnes" or "Monthly volume, tonnes".
    var title: String {
        switch bucket {
        case .week: "Weekly volume, tonnes"
        case .month: "Monthly volume, tonnes"
        }
    }

    /// e.g. "Weekly volume for the last 8 weeks, from 19.2 tonnes to 29.3 tonnes this week".
    var accessibilitySummary: String {
        let name = bucket == .week ? "Weekly volume" : "Monthly volume"
        let period = bucket == .week ? "weeks" : "months"
        let current = bucket == .week ? "this week" : "this month"
        guard let first = bars.first, let last = bars.last else { return name }
        return "\(name) for the last \(bars.count) \(period), from \(first.accessibilityValue) to \(last.accessibilityValue) \(current)"
    }

    // MARK: - Initializers
    init(stats: WorkoutStats, range: StatsRange) {
        let periods = stats.volumeChart(for: range)
        let bars = periods.enumerated().map { index, period in
            VolumeChartBar(period: period, offsetFromCurrent: periods.count - 1 - index, bucket: range.bucket)
        }
        let currentVolume = periods.last?.totals.volume ?? 0
        let currentName = range.bucket == .week ? "This week" : "This month"

        self.range = range
        self.bars = bars
        self.scale = VolumeChartScale(maxValue: bars.map(\.tonnes).max() ?? 0)
        self.currentValueText = currentVolume.volumeCompactFormatted
        self.currentAccessibilityLabel = "\(currentName), \(VolumeChartBar.spokenVolume(currentVolume))"
        self.change = VolumeChange(comparison: stats.volumeComparison(for: range))
    }
}
