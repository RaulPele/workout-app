//
//  DragonPose.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - DragonPose
/// What the dragon is doing in a picture that gets shared. The raw values are in the images' names.
enum DragonPose: String, CaseIterable, Identifiable, Sendable {
    /// A wink and a flex.
    case flex
    /// The flex, breathing fire.
    case flexWithFire = "flex-fire"
    /// Up in the air, breathing fire.
    case flightWithFire = "flight-fire"
    /// Feet on the ground, breathing fire.
    case fireball
    /// Just hatched, or just grown into this stage.
    case grown

    // MARK: - Properties
    var id: Self { self }
}
