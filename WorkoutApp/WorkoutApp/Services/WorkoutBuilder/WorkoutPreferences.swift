//
//  WorkoutPreferences.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - WorkoutPreferences
/// What the user chose the last time they asked for a workout, to start from the next time.
struct WorkoutPreferences: Codable, Hashable {

    // MARK: - Properties
    /// `nil` until the user has been asked.
    var equipment: AvailableEquipment?
    var minutes = 45
    var goal: WorkoutGoal = .muscle
    var avoiding: Set<WorkoutAvoidance> = []

    // MARK: - Computed Properties
    /// These choices with nothing said about what to train.
    var choices: WorkoutChoices {
        WorkoutChoices(
            minutes: minutes,
            goal: goal,
            equipment: (equipment ?? AvailableEquipment()).equipment,
            avoiding: avoiding
        )
    }
}
