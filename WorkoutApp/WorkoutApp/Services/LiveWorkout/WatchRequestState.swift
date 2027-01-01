//
//  WatchRequestState.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - WatchRequestState
/// What became of the last thing this iPhone asked of the workout on the Watch. Once the Watch has done it, it
/// shows in the workout, and there's no state any more.
enum WatchRequestState: Equatable {
    case sending(LiveWorkoutRequest.Action)
    /// Nothing came back in time, so it isn't done as far as this iPhone knows.
    case noAnswer(LiveWorkoutRequest.Action)
    /// The Watch didn't do it, because the workout had changed.
    case declined(LiveWorkoutRequest.Action)

    // MARK: - Computed Properties
    var action: LiveWorkoutRequest.Action {
        switch self {
        case .sending(let action), .noAnswer(let action), .declined(let action): action
        }
    }

    var isSending: Bool {
        if case .sending = self { true } else { false }
    }
}
