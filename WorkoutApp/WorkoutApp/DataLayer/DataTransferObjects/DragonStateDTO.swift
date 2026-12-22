//
//  DragonStateDTO.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import SwiftData

@Model
class DragonStateDTO: DomainConvertible {

    // MARK: - Properties
    @Attribute(.unique) var id: UUID
    /// The clothes' raw values, so a name this version doesn't know falls back to the default
    /// instead of failing to load.
    var headwear: String
    var neckwear: String
    var updatedAt: Date

    // MARK: - Initializers
    init(from state: DragonState) {
        id = state.id
        headwear = state.outfit.headwear.rawValue
        neckwear = state.outfit.neckwear.rawValue
        updatedAt = .now
    }

    // MARK: - Mutation
    func apply(_ state: DragonState) {
        headwear = state.outfit.headwear.rawValue
        neckwear = state.outfit.neckwear.rawValue
        updatedAt = .now
    }

    // MARK: - DomainConvertible
    func toDomain() -> DragonState {
        let standard = DragonOutfit()
        return DragonState(outfit: DragonOutfit(
            headwear: DragonHeadwear(rawValue: headwear) ?? standard.headwear,
            neckwear: DragonNeckwear(rawValue: neckwear) ?? standard.neckwear
        ))
    }
}
