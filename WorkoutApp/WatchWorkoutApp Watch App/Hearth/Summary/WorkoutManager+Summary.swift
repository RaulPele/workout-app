//
//  WorkoutManager+Summary.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import HealthKit

extension WorkoutManager {

    /// The workout that just ended, for the Summary screen. `trainingHistory` has it already by the time the
    /// summary shows.
    func summary(trainingHistory: TrainingHistory?) -> WorkoutSummary {
        WorkoutSummary(
            workoutName: progress?.template.name,
            duration: workout?.duration,
            exercises: exercisesToSave,
            activeEnergy: workout.map(Self.activeEnergy),
            averageHeartRate: averageHeartRate,
            celebration: celebration(in: trainingHistory)
        )
    }

    // MARK: - Private Methods
    private func celebration(in trainingHistory: TrainingHistory?) -> WorkoutCelebration? {
        guard exercisesToSave.contains(where: { !$0.sets.isEmpty }),
              let trainingHistory,
              let streak = trainingHistory.streak().current else { return nil }
        return WorkoutCelebration(streakDay: streak.length, stage: trainingHistory.stage)
    }

    private static func activeEnergy(of workout: HKWorkout) -> Double {
        workout.statistics(for: HKQuantityType(.activeEnergyBurned))?
            .sumQuantity()?
            .doubleValue(for: .kilocalorie()) ?? 0
    }
}
