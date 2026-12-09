//
//  ExerciseChartScale.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - ExerciseChartScale
/// The value axis of Exercise detail's chart: a range on round numbers with a little room around
/// the line, and the gridlines to label, e.g. 80, 90, 100 for est. 1RMs from 84 to 96 kg.
///
/// The axis doesn't start at zero, so the line fills the card, but it always spans at least 5% of
/// the top value (and 4 units), so a 1 kg wobble doesn't look like a leap.
struct ExerciseChartScale: Equatable {

    // MARK: - Properties
    let domain: ClosedRange<Double>
    /// Gridline values, lowest first, from the bottom of `domain` to its top.
    let ticks: [Double]

    // MARK: - Initializers
    init(values: [Double]) {
        guard let low = values.min(), let high = values.max() else {
            domain = 0...10
            ticks = [0, 5, 10]
            return
        }

        let span = max(high - low, high * 0.05, 4)
        let step = Self.roundStep(atLeast: span / 2)
        // More room above the line than below it, for the label on the latest point.
        let lower = max(0, ((low - span * 0.15) / step).rounded(.down) * step)
        let upper = max(lower + step, ((high + span * 0.3) / step).rounded(.up) * step)

        domain = lower...upper
        let count = Int(((upper - lower) / step).rounded())
        ticks = (0...count).map { lower + Double($0) * step }
    }

    // MARK: - Private Methods
    /// The smallest of 1, 2 or 5 times a power of ten that is at least `value`.
    private static func roundStep(atLeast value: Double) -> Double {
        guard value > 0 else { return 1 }
        let magnitude = pow(10, log10(value).rounded(.down))
        return [1.0, 2, 5, 10].map { $0 * magnitude }.first { $0 >= value } ?? 10 * magnitude
    }
}
