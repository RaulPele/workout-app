//
//  DragonOutfit.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - DragonOutfit
/// What the dragon has on: one thing on his head, one around his neck.
struct DragonOutfit: Hashable, Sendable {

    // MARK: - Properties
    var headwear: DragonHeadwear = .sweatband
    var neckwear: DragonNeckwear = .none

    // MARK: - Computed Properties
    /// What a still image shows of it: his headwear first.
    var mainClothing: DragonClothing? {
        DragonClothing.allCases.first { wears($0) }
    }

    // MARK: - Public Methods
    func wears(_ clothing: DragonClothing) -> Bool {
        switch clothing {
        case .sweatband: headwear == .sweatband
        case .cap: headwear == .cap
        case .scarf: neckwear == .scarf
        }
    }

    /// This outfit with `clothing` put on, or taken off when he's wearing it. The cap and the
    /// sweatband take each other's place.
    func toggling(_ clothing: DragonClothing) -> DragonOutfit {
        var outfit = self
        let isWorn = wears(clothing)
        switch clothing {
        case .sweatband: outfit.headwear = isWorn ? .none : .sweatband
        case .cap: outfit.headwear = isWorn ? .none : .cap
        case .scarf: outfit.neckwear = isWorn ? .none : .scarf
        }
        return outfit
    }

    /// This outfit without what isn't in `unlocked`, e.g. after the workouts that earned the cap
    /// were removed. The sweatband goes back on in the cap's place.
    func limited(to unlocked: Set<AchievementReward>) -> DragonOutfit {
        var outfit = self
        if headwear == .cap, !unlocked.contains(.cap) {
            outfit.headwear = .sweatband
        }
        if neckwear == .scarf, !unlocked.contains(.scarf) {
            outfit.neckwear = .none
        }
        return outfit
    }
}
