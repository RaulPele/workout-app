//
//  Workout+Freestyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import Foundation

// MARK: - Workout Freestyle
extension Workout {
    private static let freestyleName = "Freestyle"

    /// The plan of a freestyle workout: nothing yet. `WorkoutProgress.planToSave` fills it in from what was logged.
    static func freestyle() -> Workout {
        Workout(id: UUID(), name: freestyleName, exercises: [])
    }

    /// Whether this is the plan of a freestyle workout. Only the name says so once the session is saved.
    var isFreestylePlan: Bool {
        name == Self.freestyleName
    }
}
