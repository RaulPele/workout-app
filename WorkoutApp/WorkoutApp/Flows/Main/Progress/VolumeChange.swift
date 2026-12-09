//
//  VolumeChange.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - VolumeChange
/// The line next to the volume chart's current value: "+8% vs last week". It compares the
/// current week or month so far with the previous one up to the same day (`PeriodComparison`).
struct VolumeChange: Equatable {

    // MARK: - Direction
    enum Direction: Equatable {
        case up
        case down
        /// Within half a percent either way.
        case same
    }

    // MARK: - Properties
    let direction: Direction
    /// "+8% vs last week", "−12% vs last month", "Same as last week".
    let text: String
    /// "Up 8% on the same days last week".
    let accessibilityLabel: String

    // MARK: - Initializers
    /// `nil` when the previous week or month had no volume by this point, so there's nothing to
    /// compare with.
    init?(comparison: PeriodComparison) {
        guard let ratio = comparison.volumeChangeRatio else { return nil }
        let period = comparison.bucket == .week ? "week" : "month"
        let percent = abs(ratio).formatted(.percent.precision(.fractionLength(0)))

        if (abs(ratio) * 100).rounded() == 0 {
            direction = .same
            text = "Same as last \(period)"
            accessibilityLabel = "About the same as the same days last \(period)"
        } else if ratio > 0 {
            direction = .up
            text = "+\(percent) vs last \(period)"
            accessibilityLabel = "Up \(percent) on the same days last \(period)"
        } else {
            direction = .down
            text = "\u{2212}\(percent) vs last \(period)"
            accessibilityLabel = "Down \(percent) on the same days last \(period)"
        }
    }
}
