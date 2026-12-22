//
//  DragonReaction.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - DragonReaction
/// Something for the dragon to do once. Every value is a new request, so the same move can be
/// asked for again.
struct DragonReaction: Equatable {

    // MARK: - Move
    /// The raw values are the Rive file's triggers.
    enum Move: String {
        /// A wink and a flex, 1.5 seconds. The egg hops.
        case flex = "setDone"
        /// A fireball, 2.5 seconds. It wakes him up.
        case fireball = "workoutDone"
        /// Up in the air, 3 seconds.
        case flight = "milestone"
    }

    // MARK: - Properties
    let move: Move

    private let id = UUID()
}
