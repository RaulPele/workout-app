//
//  NewExercise.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - NewExercise
/// An exercise about to be made, for presenting New Exercise.
struct NewExercise: Identifiable {
    let id = UUID()
    /// Filled in from the search, or empty.
    var name = ""
}
