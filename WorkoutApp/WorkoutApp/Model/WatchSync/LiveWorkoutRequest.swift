//
//  LiveWorkoutRequest.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - LiveWorkoutRequest
/// Something the iPhone asks of the workout that's running on the Watch. The Watch does it, or not, and the
/// iPhone sees in the next `LiveWorkoutUpdate` what became of it.
///
/// It can arrive late, twice, or after the same was done on the Watch. So it says what it's about, and the Watch
/// leaves it alone when that's not how things are any more.
struct LiveWorkoutRequest: Codable, Equatable, Identifiable, Sendable {

    // MARK: - Action
    enum Action: Codable, Equatable, Sendable {
        case logSet(WorkoutSetID, reps: Int, weight: Double)
        /// Skips the rest before that set.
        case skipRest(before: WorkoutSetID)
        /// Does a later exercise first, instead of the one whose first set is next.
        case swapExercise(before: WorkoutSetID, with: Exercise.ID)
        case pause
        case resume
        /// Ends the workout and saves it.
        case end
        /// Throws the workout away, if it still has only the sets that the user was told about.
        case discard(loggedSetCount: Int)
    }

    // MARK: - Properties
    let id: UUID
    let sentAt: Date
    /// When the workout it's for started, so it can't touch the one after it.
    let workoutStartDate: Date
    let action: Action

    /// How long the iPhone waits for the Watch. After that it says that nothing happened, so the Watch doesn't do
    /// it any more either. Both have the same time: a Watch takes it from its iPhone.
    static let timeLimit: TimeInterval = 8

    // MARK: - Initializers
    init(action: Action, workoutStartDate: Date, sentAt: Date = .now) {
        self.id = UUID()
        self.sentAt = sentAt
        self.workoutStartDate = workoutStartDate
        self.action = action
    }

    // MARK: - Public Methods
    func isExpired(at date: Date) -> Bool {
        date.timeIntervalSince(sentAt) > Self.timeLimit
    }
}

// MARK: - Action Outcome
extension LiveWorkoutRequest.Action {
    /// Whether the workout is now as the action wants it, no matter which device did it.
    func isDone(in update: LiveWorkoutUpdate) -> Bool {
        let progress = update.progress
        switch self {
        case .logSet(let set, _, _):
            return progress.isLogged(set)
        case .skipRest(let set):
            return !progress.isResting || progress.currentSetID != set
        case .swapExercise(_, let exerciseID):
            return progress.currentExercise?.id == exerciseID
        case .pause:
            return update.isPaused
        case .resume:
            return !update.isPaused
        case .end, .discard:
            return false // there's no update any more then: the link closes with the workout
        }
    }
}
