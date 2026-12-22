//
//  AchievementProgress+Formatting.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

extension AchievementProgress {

    /// How far a locked achievement is: "7 of 10", "Longest so far: 21 of 30 days", "417 of 500 t".
    /// Rounded down, so it never reads as done while it's locked.
    var progressText: String {
        text(tonnes: "t")
    }

    /// `progressText` as VoiceOver should say it: "417 of 500 tonnes".
    var spokenProgressText: String {
        text(tonnes: "tonnes")
    }

    // MARK: - Private Methods
    private func text(tonnes: String) -> String {
        switch achievement {
        case .fullSet:
            "\(count()) groups this week"
        case .newBest, .warmedUp, .regular, .recordBreaker, .oldHand:
            count()
        case .kindling, .slowBurn, .eternalFlame:
            // Not the current streak, which Home shows and which may be shorter.
            "\(value > 0 ? "Longest so far: " : "")\(count()) days"
        case .wellRounded:
            "\(count()) weeks"
        case .heavyHaul:
            "\(count(per: 1000)) \(tonnes)"
        case .levelUp:
            "\(value > 0 ? "Best lift so far: " : "")\(count(per: 0.01))%"
        }
    }

    /// "7 of 10", in units of `unit`.
    private func count(per unit: Double = 1) -> String {
        // The hair keeps 0.29 / 0.01 from coming out as 28.
        let done = Int(value / unit + 1e-6)
        let target = Int((achievement.target / unit).rounded())
        return "\(min(done, isUnlocked ? target : target - 1).formatted()) of \(target.formatted())"
    }
}
