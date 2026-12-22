//
//  DragonState.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - DragonState
/// The one thing about the dragon that's saved: what the user dressed him in. His stage and heat
/// come from the sessions.
struct DragonState: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    /// Always the same, so there's never more than one record.
    static let recordID = UUID(uuid: (0xD2, 0xA6, 0x0F, 0x1E, 0, 0, 0x40, 0, 0x80, 0, 0, 0, 0, 0, 0, 1))

    var id: UUID { Self.recordID }

    var outfit = DragonOutfit()
}
