//
//  ExerciseSwapScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseSwapScreen
/// Resolves dependencies from the environment and shows Swap Exercise.
/// Push it onto the workout editor's navigation stack.
struct ExerciseSwapScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer

    let exercise: Exercise
    /// The whole workout's, `exercise` included.
    let workoutExercises: [Exercise]
    /// What the workout was suggested for. `nil` for another workout, which goes by what the user chose last.
    let choices: WorkoutChoices?
    let onSwap: (ExerciseDefinition) -> Void

    // MARK: - Body
    var body: some View {
        ExerciseSwapView(
            viewModel: ExerciseSwapViewModel(
                exercise: exercise,
                workoutExercises: workoutExercises,
                choices: choices ?? dependencyContainer.workoutPreferencesStore.preferences.choices,
                libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                catalogRepository: dependencyContainer.exerciseCatalogRepository,
                preferencesStore: dependencyContainer.workoutPreferencesStore
            ),
            onSwap: onSwap
        )
    }
}
