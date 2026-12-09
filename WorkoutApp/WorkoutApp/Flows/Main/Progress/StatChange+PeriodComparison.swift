//
//  StatChange+PeriodComparison.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - StatChange + PeriodComparison
extension StatChange {

    /// The line next to the volume chart's current value: "+8% vs last week". It compares the
    /// current week or month so far with the previous one up to the same day. `nil` when the
    /// previous week or month had no volume by this point, so there's nothing to compare with.
    init?(comparison: PeriodComparison) {
        guard let ratio = comparison.volumeChangeRatio else { return nil }
        let period = comparison.bucket == .week ? "week" : "month"
        let percent = abs(ratio).formatted(.percent.precision(.fractionLength(0)))

        if (abs(ratio) * 100).rounded() == 0 {
            self.init(
                direction: .same,
                text: "Same as last \(period)",
                accessibilityLabel: "About the same as the same days last \(period)"
            )
        } else if ratio > 0 {
            self.init(
                direction: .up,
                text: "+\(percent) vs last \(period)",
                accessibilityLabel: "Up \(percent) on the same days last \(period)"
            )
        } else {
            self.init(
                direction: .down,
                text: "\u{2212}\(percent) vs last \(period)",
                accessibilityLabel: "Down \(percent) on the same days last \(period)"
            )
        }
    }
}
