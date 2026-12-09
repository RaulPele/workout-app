//
//  StatChange+WeekComparison.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - StatChange + WeekComparison
/// The changes on Home's "This week" card: this week so far against last week up to the same
/// weekday. Each is `nil` when last week had nothing by this point, so there's nothing to compare
/// with.
extension StatChange {

    /// "+1", "−2" or "Same": workouts.
    static func workouts(_ comparison: WeekComparison) -> StatChange? {
        guard comparison.lastWeek.sessionCount > 0 else { return nil }
        let change = comparison.sessionCountChange
        let count = abs(change).formatted()

        if change == 0 {
            return .sameAsLastWeek
        } else if change > 0 {
            return StatChange(direction: .up, text: "+\(count)", accessibilityLabel: "\(count) more than the same days last week")
        } else {
            return StatChange(direction: .down, text: "\u{2212}\(count)", accessibilityLabel: "\(count) fewer than the same days last week")
        }
    }

    /// "+19 min", "−1h 5m" or "Same" (under half a minute either way): training time.
    static func time(_ comparison: WeekComparison) -> StatChange? {
        guard comparison.lastWeek.sessionCount > 0 else { return nil }
        let change = comparison.durationChange
        let minutes = (abs(change) / 60).rounded()
        guard minutes > 0 else { return .sameAsLastWeek }

        let amount = minutes * 60
        let text = minutes < 60 ? amount.minutesFormatted : amount.durationCompactFormatted
        let spoken = Duration.seconds(amount).formatted(.units(allowed: [.hours, .minutes], width: .wide))

        if change > 0 {
            return StatChange(direction: .up, text: "+\(text)", accessibilityLabel: "\(spoken) more than the same days last week")
        } else {
            return StatChange(direction: .down, text: "\u{2212}\(text)", accessibilityLabel: "\(spoken) less than the same days last week")
        }
    }

    /// "+6%", "−12%" or "Same" (within half a percent): volume, as on Progress's volume card.
    static func volume(_ comparison: WeekComparison) -> StatChange? {
        guard let ratio = comparison.volumeChangeRatio else { return nil }
        let percent = abs(ratio).formatted(.percent.precision(.fractionLength(0)))

        if (abs(ratio) * 100).rounded() == 0 {
            return .sameAsLastWeek
        } else if ratio > 0 {
            return StatChange(direction: .up, text: "+\(percent)", accessibilityLabel: "Up \(percent) on the same days last week")
        } else {
            return StatChange(direction: .down, text: "\u{2212}\(percent)", accessibilityLabel: "Down \(percent) on the same days last week")
        }
    }

    // MARK: - Private
    private static let sameAsLastWeek = StatChange(
        direction: .same,
        text: "Same",
        accessibilityLabel: "About the same as the same days last week"
    )
}
