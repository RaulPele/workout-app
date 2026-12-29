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

    // MARK: - Properties
    var workout: Workout? {
        switch self {
        case .empty: nil
        case .saved(let workout), .prefilled(let workout, _): workout
        }
    }

    var suggestion: WorkoutEditorSuggestion? {
        if case .prefilled(_, let suggestion) = self { return suggestion }
        return nil
    }
}
