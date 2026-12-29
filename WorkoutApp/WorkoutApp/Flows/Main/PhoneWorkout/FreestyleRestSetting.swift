//
//  FreestyleRestSetting.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - FreestyleRestSetting
/// The rest between sets that exercises start with in a freestyle workout: the last one picked, also in an earlier
/// workout.
struct FreestyleRestSetting {

    // MARK: - Properties
    /// Seconds. No rest at all isn't offered: the rest screen is where it's changed.
    static let range = 15...600
    static let step = 15

    private let defaults: UserDefaults
    private static let key = "freestyleRestSeconds"

    var seconds: Int {
        get {
            guard let saved = defaults.object(forKey: Self.key) as? Int else { return ExerciseDraft.defaultRestSeconds }
            return min(max(saved, Self.range.lowerBound), Self.range.upperBound)
        }
        nonmutating set {
            defaults.set(newValue, forKey: Self.key)
        }
    }

    // MARK: - Initializers
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }
}
