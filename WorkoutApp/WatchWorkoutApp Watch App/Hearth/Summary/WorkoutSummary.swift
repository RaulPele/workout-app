//
//  WorkoutSummary.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - WorkoutSummary
/// What the Summary screen says about a workout that was just saved.
struct WorkoutSummary: Equatable {

    // MARK: - Properties
    /// `nil` when the app lost its progress and only saved what HealthKit had recorded.
    let workoutName: String?
    /// `nil` when HealthKit saved the workout but didn't return it, which it does while the Watch is locked.
    let duration: TimeInterval?
    let exercises: [PerformedExercise]
    /// In kilocalories. `nil` in the same case as `duration`.
    let activeEnergy: Double?
    /// In beats per minute. 0 when the Watch got no reading.
    let averageHeartRate: Double
    /// `nil` when nothing was logged, or the iPhone hasn't sent the streak yet.
    let celebration: WorkoutCelebration?

    // MARK: - Computed Properties
    /// "Push Day, done"
    var title: String {
        workoutName.map { "\($0), done" } ?? "Workout done"
    }

    var stats: [SummaryStat] {
        typealias ID = WatchAccessibilityID.Summary
        return [
            SummaryStat(
                label: "Total time",
                value: duration?.clockFormatted,
                spokenValue: duration.map(Self.spokenDuration),
                accessibilityID: ID.totalTime
            ),
            SummaryStat(label: "Sets logged", value: setCount.formatted(), accessibilityID: ID.setsLogged),
            // As on the iPhone: bodyweight sets have no weight to add up, so 0 isn't a result.
            SummaryStat(label: "Volume", value: volume > 0 ? volume.volumeFormatted : nil, accessibilityID: ID.volume),
            SummaryStat(
                label: "Active energy",
                value: activeEnergy.map { Self.energy($0, width: .abbreviated) },
                spokenValue: activeEnergy.map { Self.energy($0, width: .wide) },
                accessibilityID: ID.activeEnergy
            ),
            SummaryStat(
                label: "Avg heart rate",
                value: heartRateText.map { "\($0) bpm" },
                spokenValue: heartRateText.map { "\($0) beats per minute" },
                accessibilityID: ID.averageHeartRate
            )
        ]
    }

    // MARK: - Private Properties
    private var setCount: Int {
        exercises.reduce(0) { $0 + $1.sets.count }
    }

    private var volume: Double {
        exercises.reduce(0) { $0 + $1.volume }
    }

    private var heartRateText: String? {
        averageHeartRate > 0 ? averageHeartRate.formatted(.number.precision(.fractionLength(0))) : nil
    }

    // MARK: - Private Methods
    private static func spokenDuration(_ duration: TimeInterval) -> String {
        Duration.seconds(duration).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }

    private static func energy(_ kilocalories: Double, width: Measurement<UnitEnergy>.FormatStyle.UnitWidth) -> String {
        Measurement(value: kilocalories, unit: UnitEnergy.kilocalories)
            .formatted(
                .measurement(
                    width: width,
                    usage: .workout,
                    numberFormatStyle: .number.precision(.fractionLength(0))
                )
            )
    }
}

// MARK: - Mocks
#if DEBUG
extension WorkoutSummary {
    static let mocked = WorkoutSummary(
        workoutName: "Push Day",
        duration: 54 * 60 + 12,
        exercises: [.mockedBBBenchPress, .mockedBBSquats],
        activeEnergy: 386,
        averageHeartRate: 131,
        celebration: WorkoutCelebration(streakDay: 13, stage: .hatchling)
    )

    /// Ended seconds after it started: nothing logged, no heart rate yet.
    static let mockedEmpty = WorkoutSummary(
        workoutName: "Push Day",
        duration: 8,
        exercises: [],
        activeEnergy: 0,
        averageHeartRate: 0,
        celebration: nil
    )
}
#endif
