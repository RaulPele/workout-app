//
//  LiveWorkoutMessage.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - LiveWorkoutMessage
/// What the iPhone sends over the mirrored workout. The Watch only ever sends `LiveWorkoutUpdate`.
enum LiveWorkoutMessage: Codable, Equatable, Sendable {
    /// The iPhone has just connected, and has nothing to show yet.
    case sendState
    case request(LiveWorkoutRequest)
}
