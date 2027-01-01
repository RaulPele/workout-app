//
//  SuggestWorkoutScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SuggestWorkoutScreen
/// Resolves dependencies from the environment and shows Suggest a Workout, with its own navigation stack.
/// Present it with `fullScreenCover`.
struct SuggestWorkoutScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer

    let onSaved: (Workout) -> Void

    // MARK: - Body
    var body: some View {
        SuggestWorkoutView(
            viewModel: SuggestWorkoutViewModel(
                workoutRepository: dependencyContainer.workoutTemplateRepository,
                catalogRepository: dependencyContainer.exerciseCatalogRepository,
                preferencesStore: dependencyContainer.workoutPreferencesStore
            ),
            onSaved: onSaved
        )
    }
}
