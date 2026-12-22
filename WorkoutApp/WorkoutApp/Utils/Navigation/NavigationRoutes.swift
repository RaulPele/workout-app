//
//  NavigationRoutes.swift
//  WorkoutApp
//
//  Created by Raul Pele on [Date]
//

import Foundation

/// Navigation route for Workout Details screen
struct WorkoutRoute: Hashable {
    let workout: WorkoutSession
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(workout.id)
    }
    
    static func == (lhs: WorkoutRoute, rhs: WorkoutRoute) -> Bool {
        lhs.workout.id == rhs.workout.id
    }
}

/// Navigation route for the read-only Workout Template Detail screen
struct WorkoutTemplateDetailRoute: Hashable {
    let workoutId: UUID
}

/// Navigation route for the "Your dragon" screen, which Home pushes from its streak card
struct DragonRoute: Hashable {}

/// Navigation route for the Sessions list (every logged session, week by week), which the
/// Progress tab pushes from "All sessions"
struct SessionListRoute: Hashable {}

/// Navigation route for the Exercise detail screen. Any `NavigationStack` can push it once its
/// root view applies `.exerciseDetailDestination()`.
struct ExerciseDetailRoute: Hashable {
    let definition: ExerciseDefinition
}
