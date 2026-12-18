//
//  HeartRateChartScale.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - HeartRateChartScale
/// The heart-rate chart's value axis: a range a little wider than the line, on tens, and two or so
/// round gridlines inside it, e.g. 100 and 150 for a line from 96 to 160.
///
/// Gridlines stay off the range's edges, so their labels never sit on the plot's top or bottom.
struct HeartRateChartScale: Equatable {

    // MARK: - Properties
    let domain: ClosedRange<Double>
    /// Gridline values, lowest first.
    let ticks: [Double]

    /// Room kept above and below the line, in beats per minute.
    private static let margin: Double = 5
    /// Gridline steps, roundest first: the first one with two gridlines in the range wins.
    private static let steps: [Double] = [50, 25, 20, 10]

    // MARK: - Initializers
    init(values: [Double]) {
        guard let low = values.min(), let high = values.max() else {
            domain = 60...180
            ticks = [100, 150]
            return
        }

        let lower = ((low - Self.margin) / 10).rounded(.down) * 10
        let upper = ((high + Self.margin) / 10).rounded(.up) * 10
        domain = lower...upper

        let candidates = Self.steps.map { Self.ticks(strictlyInside: lower...upper, step: $0) }
        ticks = candidates.first { $0.count >= 2 } ?? candidates.last ?? []
    }

    // MARK: - Private Methods
    /// Multiples of `step` inside `range`, not on its edges.
    private static func ticks(strictlyInside range: ClosedRange<Double>, step: Double) -> [Double] {
        let first = (range.lowerBound / step).rounded(.down) * step + step
        return Array(stride(from: first, to: range.upperBound, by: step))
    }
}
