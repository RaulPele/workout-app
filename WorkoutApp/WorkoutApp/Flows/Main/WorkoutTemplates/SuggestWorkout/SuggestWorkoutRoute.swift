//
//  SuggestWorkoutRoute.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - SuggestWorkoutRoute
/// The screens pushed from Suggest a Workout.
enum SuggestWorkoutRoute: Hashable {
    case equipment
    case muscles
    case avoid
    /// The suggestion, in the workout editor.
    case result
}
