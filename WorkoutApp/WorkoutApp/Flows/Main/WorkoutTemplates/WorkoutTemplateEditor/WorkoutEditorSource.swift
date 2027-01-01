//
//  WorkoutEditorSource.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - WorkoutEditorSource
/// What the workout editor opens with.
enum WorkoutEditorSource {
    case empty
    /// A saved workout, to change.
    case saved(Workout)
    /// New Workout with everything filled in. Saving keeps the workout's own id, and a name that's taken
    /// gets a number.
    case prefilled(Workout, suggestion: WorkoutEditorSuggestion?)
    /// A session's plan, to make a new workout from. The workout keeps its ID, so its history is there from
    /// the start. A freestyle plan still needs a name.
    case sessionPlan(Workout)

    // MARK: - Properties
    var workout: Workout? {
        switch self {
        case .empty: nil
        case .saved(let workout), .prefilled(let workout, _), .sessionPlan(let workout): workout
        }
    }

    /// The editor opens without a name, so the keyboard comes up right away.
    var needsName: Bool {
        switch self {
        case .empty: true
        case .saved, .prefilled: false
        case .sessionPlan(let plan): plan.isFreestylePlan
        }
    }

    var suggestion: WorkoutEditorSuggestion? {
        if case .prefilled(_, let suggestion) = self { return suggestion }
        return nil
    }
}
