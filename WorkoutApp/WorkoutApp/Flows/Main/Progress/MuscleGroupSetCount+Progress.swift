//
//  MuscleGroupSetCount+Progress.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - MuscleGroupSetCount
extension MuscleGroupSetCount {

    /// What VoiceOver reads for a row of "Sets by muscle group": "Chest, 68 sets".
    var accessibilityText: String {
        "\(category.title), \(setCount.formatted()) \(setCount == 1 ? "set" : "sets")"
    }
}
