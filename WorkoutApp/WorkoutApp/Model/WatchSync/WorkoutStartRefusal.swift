//
//  WorkoutStartRefusal.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation

// MARK: - WorkoutStartRefusal
/// The Watch got a `WorkoutStartRequest`, but can't start the workout. Sent so the iPhone can say why instead of
/// waiting. When it doesn't get there, the iPhone just runs out of time.
///
/// A Watch that already has a workout sends that one instead, and the iPhone shows it.
struct WorkoutStartRefusal: Codable, Equatable, Sendable {

    // MARK: - Reason
    enum Reason: String, Codable, Sendable {
        /// The Watch app closed on a workout that has sets. Starting another would delete them.
        case unfinishedWorkout
        case noHealthAccess
        case startFailed
    }

    // MARK: - Properties
    let startID: WorkoutStartRequest.ID
    let reason: Reason
}
