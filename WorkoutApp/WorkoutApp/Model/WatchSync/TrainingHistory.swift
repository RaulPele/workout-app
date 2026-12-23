//
//  TrainingHistory.swift
//  WorkoutApp
//
//  Created by Raul Pele on 23.12.2026.
//

import Foundation

// MARK: - TrainingHistory
/// What the Watch needs to know about past workouts to work out the streak and the dragon's stage itself.
/// It gets dates rather than a finished number, so it stays right on another day and right after a workout,
/// before the iPhone has heard about either.
///
/// Only workouts with a logged set count, as on the iPhone.
struct TrainingHistory: Codable, Equatable, Sendable {

    // MARK: - Properties
    /// A moment in each workout of the latest streak, oldest first.
    let workoutDates: [Date]
    /// All workouts ever, which is what makes the dragon grow.
    let workoutCount: Int

    // MARK: - Computed Properties
    var stage: DragonStage {
        DragonStage(workoutCount: workoutCount)
    }

    // MARK: - Public Methods
    func streak(now: Date = .now, calendar: Calendar = .current) -> TrainingStreak {
        TrainingStreak(trainingDates: workoutDates, now: now, calendar: calendar)
    }

    /// Whether a workout from then is in here already. Workouts reach the iPhone in order, so anything up to
    /// the latest one is.
    func includes(_ date: Date) -> Bool {
        workoutDates.last.map { date <= $0 } ?? false
    }

    /// With these workouts too, leaving out the ones already in here.
    func adding(_ dates: [Date]) -> TrainingHistory {
        let newDates = dates.filter { !includes($0) }.sorted()
        return TrainingHistory(workoutDates: workoutDates + newDates, workoutCount: workoutCount + newDates.count)
    }
}
