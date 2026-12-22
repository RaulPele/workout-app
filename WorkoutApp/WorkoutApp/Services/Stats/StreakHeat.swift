//
//  StreakHeat.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - StreakHeat
/// How hot the streak burns, 0–100: the dragon's `heat`.
///
/// It climbs with the streak's length (`anchors`, straight lines in between) and tops out at 30
/// days. The first two rest days don't cool it. The third takes off 10 and the last day to train
/// 20, but a streak that's still alive never drops below 15. Without one, 8 is left.
struct StreakHeat: Hashable, Sendable {

    // MARK: - Properties
    /// 0–100.
    let value: Int

    /// "Gold" for 66.
    var band: HeatBand {
        HeatBand(heat: value)
    }

    // MARK: - Scale
    /// The heat at some streak lengths.
    static let anchors: [(days: Int, heat: Int)] = [(1, 25), (7, 50), (12, 66), (21, 85), (30, 100)]
    /// The least a streak that's still alive can cool to.
    static let lowestAlive = 15
    /// What's left when there's no streak.
    static let withoutStreak = 8

    // MARK: - Initializers
    /// A heat of its own, for a dragon that isn't about a streak, such as sign-in's egg.
    init(value: Int) {
        self.value = min(100, max(0, value))
    }

    init(streak: TrainingStreak) {
        guard let current = streak.current else {
            value = Self.withoutStreak
            return
        }
        let heat = Self.heat(forLength: current.length)
        let cooling = Self.cooling(daysSinceTraining: streak.daysSinceTraining ?? 0)
        value = max(Self.lowestAlive, heat - cooling)
    }

    // MARK: - Private Methods
    /// The heat right after a workout that makes the streak `length` days long.
    private static func heat(forLength length: Int) -> Int {
        guard let upperIndex = anchors.firstIndex(where: { length <= $0.days }) else {
            return anchors.last?.heat ?? 100
        }
        let upper = anchors[upperIndex]
        guard upperIndex > 0 else { return upper.heat }

        let lower = anchors[upperIndex - 1]
        let progress = Double(length - lower.days) / Double(upper.days - lower.days)
        return Int((Double(lower.heat) + progress * Double(upper.heat - lower.heat)).rounded())
    }

    private static func cooling(daysSinceTraining: Int) -> Int {
        switch daysSinceTraining {
        case ..<TrainingStreak.maxRestDays: 0
        case TrainingStreak.maxRestDays: 10
        default: 20
        }
    }
}
