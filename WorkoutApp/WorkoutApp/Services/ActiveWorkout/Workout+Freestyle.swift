//
//  Workout+Freestyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import Foundation

// MARK: - Workout Freestyle
extension Workout {
    /// The plan of a freestyle workout: nothing yet. `WorkoutProgress.planToSave` fills it in from what was logged.
    static func freestyle() -> Workout {
        Workout(id: UUID(), name: "Freestyle", exercises: [])
    }
}
