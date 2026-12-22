//
//  HKActivitySummary+Description.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import HealthKit

extension HKActivitySummary {

    /// How full each ring is, for VoiceOver: "Move 82%, Exercise 64%, Stand 100%". A ring without a goal
    /// is left out.
    var ringsDescription: String {
        let move = activityMoveMode == .appleMoveTime
            ? Self.percentage(appleMoveTime, of: appleMoveTimeGoal, in: .minute())
            : Self.percentage(activeEnergyBurned, of: activeEnergyBurnedGoal, in: .kilocalorie())
        let rings = [
            ("Move", move),
            ("Exercise", Self.percentage(appleExerciseTime, of: exerciseTimeGoal, in: .minute())),
            ("Stand", Self.percentage(appleStandHours, of: standHoursGoal, in: .count()))
        ]
        return rings
            .compactMap { name, percentage in percentage.map { "\(name) \($0)" } }
            .joined(separator: ", ")
    }

    // MARK: - Private Methods
    private static func percentage(_ value: HKQuantity, of goal: HKQuantity?, in unit: HKUnit) -> String? {
        guard let goal = goal?.doubleValue(for: unit), goal > 0 else { return nil }
        return (value.doubleValue(for: unit) / goal).formatted(.percent.precision(.fractionLength(0)))
    }
}
