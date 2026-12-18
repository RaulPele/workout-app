//
//  SessionHeartRateChart.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - SessionHeartRateChart
/// What Session detail's "Heart rate, bpm" card draws: a point per minute from the session's
/// start, its peak ("Max 162"), round gridlines and minute labels ("0 min", "15 min").
struct SessionHeartRateChart: Equatable {

    // MARK: - Properties
    let points: [HeartRateChartPoint]
    /// The highest reading in any minute, which can sit above the line of minute averages.
    let maximum: Double
    /// The lowest reading in any minute.
    let minimum: Double
    let average: Double
    /// The x axis runs from 0 to here: the session's length, or the last point if that's later.
    let durationMinutes: Double
    let scale: HeartRateChartScale

    // MARK: - Initializers
    /// `nil` without samples: the card is hidden then. `average` is the session's own figure when
    /// it has one, so the chart and the stats card agree.
    init?(samples: [HeartRateSample], session: WorkoutSession) {
        guard let first = samples.first, let maximum = samples.maximumHeartRate else { return nil }

        let start = session.activeInterval?.start ?? first.date
        let points = samples.map { sample in
            HeartRateChartPoint(minute: max(0, sample.date.timeIntervalSince(start) / 60), bpm: sample.average)
        }
        let averages = points.map(\.bpm)

        self.points = points
        self.maximum = maximum
        self.minimum = samples.map(\.minimum).min() ?? maximum
        self.average = session.averageHeartRate.flatMap { $0 > 0 ? Double($0) : nil }
            ?? averages.reduce(0, +) / Double(averages.count)
        self.durationMinutes = max(
            (session.activeInterval?.duration ?? 0) / 60,
            (points.last?.minute ?? 0) + 1
        )
        self.scale = HeartRateChartScale(values: averages)
    }

    // MARK: - Computed Properties
    /// "Max 162"
    var maximumText: String {
        "Max \(Self.bpmText(maximum))"
    }

    /// Read by VoiceOver for the whole chart.
    var accessibilitySummary: String {
        "Heart rate over \(Int(durationMinutes.rounded())) minutes, between \(Self.bpmText(minimum)) and "
            + "\(Self.bpmText(maximum)) beats per minute, average \(Self.bpmText(average))"
    }

    // MARK: - Public Methods
    /// Where to label the minutes: every 15 minutes for a typical hour, closer for short sessions
    /// and further apart for long ones. `isSparse` doubles the gap, for large text.
    func minuteTicks(isSparse: Bool) -> [Double] {
        let step = Self.minuteStep(for: durationMinutes) * (isSparse ? 2 : 1)
        return Array(stride(from: 0, through: durationMinutes, by: step))
    }

    /// Whether a minute label sits so close to the end that centring it would push it past the
    /// plot: it then ends at its tick instead.
    func isNearEnd(_ minute: Double, isSparse: Bool) -> Bool {
        let step = Self.minuteStep(for: durationMinutes) * (isSparse ? 2 : 1)
        return durationMinutes - minute < step * 0.35
    }

    /// "45 min"
    static func minuteText(_ minute: Double) -> String {
        "\(Int(minute.rounded())) min"
    }

    /// "162"
    static func bpmText(_ bpm: Double) -> String {
        bpm.rounded().formatted(.number.precision(.fractionLength(0)))
    }

    // MARK: - Private Methods
    private static func minuteStep(for duration: Double) -> Double {
        switch duration {
        case ..<20: 5
        case ..<45: 10
        case ..<100: 15
        case ..<180: 30
        default: 60
        }
    }
}
