//
//  Dragon.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - Dragon
/// The dragon as he looks right now: how grown he is, how hot his heart burns and what he wears.
struct Dragon: Hashable, Sendable {

    // MARK: - Properties
    /// The body to draw, so it stops at the last stage that has art.
    let stage: DragonStage
    let heat: StreakHeat
    let outfit: DragonOutfit

    /// Below this heat he sleeps. The Rive file decides it; this only has to say the same.
    static let sleepsBelowHeat = 15

    // MARK: - Computed Properties
    var isAsleep: Bool {
        heat.value < Self.sleepsBelowHeat
    }

    /// "Burning gold", or "Fast asleep".
    var moodText: String {
        isAsleep ? "Fast asleep" : heat.band.flameText
    }

    /// "Your dragon, hatchling, burning gold".
    var accessibilityLabel: String {
        "Your dragon, \(stage.title.lowercased()), \(moodText.lowercased())"
    }

    // MARK: - Initializers
    init(stage: DragonStage, heat: StreakHeat, outfit: DragonOutfit = DragonOutfit()) {
        self.stage = stage.drawn
        self.heat = heat
        self.outfit = outfit
    }

    /// The dragon the sessions add up to, in what the user picked for him. He doesn't grow over a
    /// workout that Workout complete still has to show, so the hatch isn't given away on Home.
    init(stats: WorkoutStats, state: DragonState) {
        self.init(
            stage: stats.dragonStage(without: state.unseenSessionIDs),
            heat: stats.streakHeat(),
            outfit: state.outfit.limited(to: stats.unlockedRewards())
        )
    }
}
