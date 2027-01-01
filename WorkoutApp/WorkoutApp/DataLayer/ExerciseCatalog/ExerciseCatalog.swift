//
//  ExerciseCatalog.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - ExerciseCatalog
/// The exercises that come with the app: free-exercise-db (Unlicense) with its ids and names, without its
/// photos, because it isn't clear where those came from.
struct ExerciseCatalog {

    // MARK: - Properties
    /// By name.
    let exercises: [ExerciseDefinition]
    /// The ones a regular gym-goer knows by name, listed in `WellKnownExercises.json`. By name too.
    let wellKnownExercises: [ExerciseDefinition]
    /// What the well-known ones need, load and count, by exercise id. For suggesting a workout.
    let marks: [String: ExerciseMarks]
    /// What the data calls the ones with a friendlier name, by exercise id. For finding them by both.
    let originalNames: [String: String]
}
