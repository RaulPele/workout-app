//
//  WorkoutStartRequest.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation

// MARK: - WorkoutStartRequest
/// The iPhone asks the Watch to start a workout. It travels with the rest of `WatchContext`, because that gets
/// through best to a Watch app that's only just opening.
///
/// The Watch can get it late, or more than once. So each has an ID that's started once, and it runs out before the
/// iPhone stops waiting: a Watch that wakes up later must not start a second workout.
struct WorkoutStartRequest: Codable, Equatable, Identifiable, Sendable {

    // MARK: - Properties
    let id: UUID
    let sentAt: Date
    /// The whole workout, because the Watch may not have it yet.
    let workout: Workout
    let isFreestyle: Bool
    /// The latest starts that the iPhone gave up on. One that did get through makes way for this one, as long as
    /// it has no sets.
    let withdrawnIDs: [UUID]

    /// How long the iPhone waits before it offers to start the workout itself.
    static let answerTime: TimeInterval = 15
    /// How long the Watch may still start it. The rest of the iPhone's time is for starting it and connecting.
    /// Both have the same time: a Watch takes it from its iPhone.
    static let timeLimit: TimeInterval = 11

    // MARK: - Initializers
    init(workout: Workout, isFreestyle: Bool, withdrawnIDs: [UUID] = [], sentAt: Date = .now) {
        self.id = UUID()
        self.sentAt = sentAt
        self.workout = workout
        self.isFreestyle = isFreestyle
        self.withdrawnIDs = withdrawnIDs
    }

    // MARK: - Public Methods
    func isExpired(at date: Date) -> Bool {
        date.timeIntervalSince(sentAt) > Self.timeLimit
    }
}
