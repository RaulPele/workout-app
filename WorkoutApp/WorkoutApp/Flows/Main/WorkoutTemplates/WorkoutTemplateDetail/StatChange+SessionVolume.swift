//
//  StatChange+SessionVolume.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import Foundation

// MARK: - StatChange + SessionVolume
extension StatChange {

    /// "+14% over 8 sessions": how a workout's volume moved from the first session on its line
    /// to the latest. "No change over 8 sessions" within half a percent. `nil` when the first
    /// session lifted nothing, so there's nothing to compare with.
    init?(volumeFrom first: Double, to latest: Double, sessionCount: Int) {
        guard first > 0 else { return nil }
        let ratio = (latest - first) / first
        let percent = abs(ratio).formatted(.percent.precision(.fractionLength(0)))
        let sessions = "\(sessionCount) sessions"

        if (abs(ratio) * 100).rounded() == 0 {
            self.init(
                direction: .same,
                text: "No change over \(sessions)",
                accessibilityLabel: "About the same across the last \(sessions)"
            )
        } else if ratio > 0 {
            self.init(
                direction: .up,
                text: "+\(percent) over \(sessions)",
                accessibilityLabel: "Up \(percent) across the last \(sessions)"
            )
        } else {
            self.init(
                direction: .down,
                text: "\u{2212}\(percent) over \(sessions)",
                accessibilityLabel: "Down \(percent) across the last \(sessions)"
            )
        }
    }
}
