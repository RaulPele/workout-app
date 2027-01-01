//
//  WorkoutEditorSuggestion.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - WorkoutEditorSuggestion
/// Where a suggested workout in the editor came from, for its length and for suggesting another one.
struct WorkoutEditorSuggestion {
    let suggester: WorkoutSuggester
    let choices: WorkoutChoices
    /// Of the suggestion the editor shows now.
    var hasShorterRests: Bool
}
