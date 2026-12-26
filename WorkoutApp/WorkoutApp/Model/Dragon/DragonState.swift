//
//  DragonState.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - DragonState
/// What's saved about the dragon: what the user dressed him in, and which workouts he still has to
/// celebrate. His stage and heat come from the sessions.
struct DragonState: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    /// Always the same, so there's never more than one record.
    static let recordID = UUID(uuid: (0xD2, 0xA6, 0x0F, 0x1E, 0, 0, 0x40, 0, 0x80, 0, 0, 0, 0, 0, 0, 1))

    var id: UUID { Self.recordID }

    var outfit = DragonOutfit()
    /// The finished sessions, from the Watch or this iPhone, that Workout complete hasn't shown yet.
    var unseenSessionIDs: Set<UUID> = []
}
