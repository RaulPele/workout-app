//
//  LiveWorkoutUpdate.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - LiveWorkoutUpdate
/// Everything the iPhone shows about a workout that's running on the Watch. Each one is complete, so one that
/// gets lost is made up for by the next.
///
/// It's only to look at: the finished workout is saved from the session the Watch sends, never from this.
struct LiveWorkoutUpdate: Codable, Equatable, Sendable {

    // MARK: - Properties
    /// Goes up with every update of a workout, so one that arrives late can be told from a newer one.
    let number: Int
    let sentAt: Date
    /// Without what the iPhone doesn't show, see `WorkoutProgress.withoutExerciseDetails`.
    let progress: WorkoutProgress
    let isPaused: Bool
    /// The workout's time at `sentAt`, without its pauses.
    let elapsedTime: TimeInterval
    /// Beats per minute. `nil` without a reading.
    let heartRate: Int?
    /// Kilocalories. `nil` without a reading.
    let activeEnergy: Int?
}
