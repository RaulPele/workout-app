//
//  MetricsViewModel.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - MetricsViewModel
/// The Metrics page: time, heart rate, energy, and how far through the whole workout the sets are.
@MainActor @Observable
final class MetricsViewModel {

    // MARK: - Properties
    private let workoutManager: WorkoutManager

    // MARK: - Computed Properties
    var startDate: Date {
        workoutManager.workoutStartDate ?? .now
    }

    var isRunning: Bool {
        workoutManager.running
    }

    /// `nil` until the sensor has a reading.
    var heartRate: Int? {
        workoutManager.heartRate > 0 ? Int(workoutManager.heartRate.rounded()) : nil
    }

    var activeEnergy: Measurement<UnitEnergy> {
        Measurement(value: workoutManager.activeEnergyBurned, unit: .kilocalories)
    }

    var loggedSetCount: Int {
        workoutManager.progress?.loggedSetCount ?? 0
    }

    var totalSetCount: Int {
        workoutManager.progress?.totalSetCount ?? 0
    }

    // MARK: - Initializers
    init(workoutManager: WorkoutManager) {
        self.workoutManager = workoutManager
    }

    // MARK: - Public Methods
    func elapsedTime(at date: Date) -> TimeInterval {
        workoutManager.elapsedTime(at: date)
    }
}
