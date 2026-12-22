//
//  WorkoutManager+Summary.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import HealthKit

extension WorkoutManager {

    /// The workout that just ended, for the Summary screen.
    var summary: WorkoutSummary {
        WorkoutSummary(
            workoutName: progress?.template.name,
            duration: workout?.duration,
            exercises: exercisesToSave,
            activeEnergy: workout.map(Self.activeEnergy),
            averageHeartRate: averageHeartRate
        )
    }

    // MARK: - Private Methods
    private static func activeEnergy(of workout: HKWorkout) -> Double {
        workout.statistics(for: HKQuantityType(.activeEnergyBurned))?
            .sumQuantity()?
            .doubleValue(for: .kilocalorie()) ?? 0
    }
}
