//
//  ExerciseProgressChart.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - ExerciseProgressChart
/// What Exercise detail's chart draws: a point per session in the window, oldest first, and how
/// to label them.
struct ExerciseProgressChart: Equatable {

    // MARK: - Metric
    enum Metric: Equatable {
        /// Each session's est. 1RM, in kilograms.
        case estimatedOneRepMax
        /// Each session's best reps, for bodyweight exercises, which get no est. 1RM.
        case bestReps
    }

    // MARK: - Properties
    let metric: Metric
    /// Oldest first.
    let points: [ExerciseChartPoint]
    /// The dates the chart spans, e.g. the last 12 weeks up to now.
    let window: ClosedRange<Date>
    let scale: ExerciseChartScale

    // MARK: - Computed Properties
    var title: String {
        switch metric {
        case .estimatedOneRepMax: "Estimated 1RM, kg"
        case .bestReps: "Best set, reps"
        }
    }

    /// The value's name for VoiceOver and the chart's audio graph.
    var valueName: String {
        switch metric {
        case .estimatedOneRepMax: "Estimated one-rep max"
        case .bestReps: "Best reps"
        }
    }

    /// e.g. "Estimated one-rep max, from 84 kg to 96 kg over 12 sessions".
    var accessibilitySummary: String {
        guard let first = points.first, let last = points.last else { return valueName }
        guard points.count > 1 else { return "\(valueName), \(valueText(last.value)) in 1 session" }
        return "\(valueName), from \(valueText(first.value)) to \(valueText(last.value)) over \(points.count) sessions"
    }

    // MARK: - Initializers
    init(metric: Metric, points: [ExerciseChartPoint], window: ClosedRange<Date>) {
        self.metric = metric
        self.points = points
        self.window = window
        self.scale = ExerciseChartScale(values: points.map(\.value))
    }

    // MARK: - Public Methods
    /// A point's value as the chart labels it, e.g. "96 kg" or "12 reps".
    func valueText(_ value: Double) -> String {
        switch metric {
        case .estimatedOneRepMax:
            return value.oneRepMaxFormatted
        case .bestReps:
            let reps = Int(value.rounded())
            return "\(reps.formatted()) \(reps == 1 ? "rep" : "reps")"
        }
    }

    /// A gridline's label: whole numbers, with no unit (the title has it).
    func tickText(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }
}
