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
    /// On the Watch's clock. Also tells an update that arrives late from a newer one.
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
    /// The iPhone's last requests that the Watch didn't do, because the workout had changed. One it did shows in
    /// the rest of this.
    let declinedRequestIDs: [UUID]
    /// The iPhone's start that this workout came from. `nil` for one that was started on the Watch.
    let startID: WorkoutStartRequest.ID?
}
