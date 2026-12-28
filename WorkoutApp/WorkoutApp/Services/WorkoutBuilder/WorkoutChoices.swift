//
//  WorkoutChoices.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutChoices
/// Everything the user picks before asking for a workout.
struct WorkoutChoices: Hashable {

    // MARK: - Properties
    static let minuteChoices = [15, 30, 45, 60, 90]

    var focus: WorkoutFocus = .fullBody
    var minutes = 45
    var goal: WorkoutGoal = .muscle
    /// Body-weight exercises are always possible.
    var equipment: Set<TrainingEquipment> = .fullGym
    var avoiding: Set<WorkoutAvoidance> = []
}
