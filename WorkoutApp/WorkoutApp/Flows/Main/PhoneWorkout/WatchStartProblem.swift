//
//  WatchStartProblem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation

// MARK: - WatchStartProblem
/// What the screen says when the workout didn't start on the Watch.
struct WatchStartProblem: Equatable {

    // MARK: - Properties
    let title: String
    let message: String

    // MARK: - Initializers
    /// - Parameters:
    ///   - reason: `nil` when the Watch didn't answer.
    ///   - workoutName: `nil` for a freestyle workout, whose name isn't one to do.
    init(reason: WorkoutStartRefusal.Reason?, workoutName: String?) {
        let advice: String
        switch reason {
        case nil:
            title = "Your Watch didn’t answer"
            advice = "Check that it’s unlocked and on your wrist."
        case .unfinishedWorkout:
            title = "Your Watch has an unfinished workout"
            advice = "Resume or discard it there first."
        case .noHealthAccess:
            title = "Your Watch needs Health access"
            advice = "Open the app there to allow it."
        case .startFailed:
            title = "Your Watch couldn’t start it"
            advice = "Check that the app has Health access there."
        }
        message = "\(advice) Or do \(workoutName ?? "it") here, without heart rate."
    }
}
