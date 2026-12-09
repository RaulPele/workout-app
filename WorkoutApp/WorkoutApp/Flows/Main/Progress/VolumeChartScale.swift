//
//  VolumeChartScale.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - VolumeChartScale
/// The value axis of Progress's volume chart, in tonnes: from zero (they're bars) to a round
/// number with room above the tallest bar for the current bar's label, e.g. 0, 10, 20, 30 for
/// weeks of up to 29.3 t.
struct VolumeChartScale: Equatable {

    // MARK: - Properties
    let domain: ClosedRange<Double>
    /// Gridline values, from zero up.
    let ticks: [Double]

    // MARK: - Initializers
    init(maxValue: Double) {
        guard maxValue > 0 else {
            domain = 0...1
            ticks = [0, 0.5, 1]
            return
        }

        let step = Self.roundStep(atLeast: maxValue / 3)
        // At least 12% above the tallest bar, for its label.
        let top = max(step, (maxValue * 1.12 / step).rounded(.up) * step)
        domain = 0...top
        let count = Int((top / step).rounded())
        ticks = (0...count).map { Double($0) * step }
    }

    // MARK: - Public Methods
    /// A gridline's or a bar's label, in tonnes with at most one decimal: "30", "2.5".
    static func tonnesText(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }

    // MARK: - Private Methods
    /// The smallest of 1, 2, 2.5 or 5 times a power of ten that is at least `value`.
    private static func roundStep(atLeast value: Double) -> Double {
        let magnitude = pow(10, log10(value).rounded(.down))
        return [1.0, 2, 2.5, 5, 10].map { $0 * magnitude }.first { $0 >= value } ?? 10 * magnitude
    }
}
