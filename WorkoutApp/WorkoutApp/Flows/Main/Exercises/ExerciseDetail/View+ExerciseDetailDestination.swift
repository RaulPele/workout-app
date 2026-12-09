//
//  View+ExerciseDetailDestination.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - View Extension
extension View {

    /// Lets the enclosing `NavigationStack` show Exercise detail: push
    /// `ExerciseDetailRoute(definition:)` with the stack's navigation manager, or use
    /// `NavigationLink(value:)`.
    ///
    /// Apply it once per stack, on the stack's root view, as the Exercises tab does. Registering
    /// the same route twice in one stack makes SwiftUI ignore one and log a warning.
    func exerciseDetailDestination() -> some View {
        navigationDestination(for: ExerciseDetailRoute.self) { route in
            ExerciseDetailScreen(definition: route.definition)
        }
    }
}
