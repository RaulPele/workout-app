//
//  ExercisePickerScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExercisePickerScreen
/// Resolves dependencies from the environment and shows the exercise picker.
/// Push it onto the workout editor's navigation stack.
struct ExercisePickerScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer

    var purpose: ExercisePickerViewModel.Purpose = .add
    let definitionIdsInWorkout: Set<String>
    /// Whether exercises that are in the workout can be added once more.
    var allowsRepeats = true
    /// Always one exercise for a swap, where closing the picker is up to the screen that pushed it.
    let onAdd: ([ExerciseDefinition]) -> Void

    // MARK: - Body
    var body: some View {
        ExercisePickerView(
            viewModel: ExercisePickerViewModel(
                libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                catalogRepository: dependencyContainer.exerciseCatalogRepository,
                preferencesStore: dependencyContainer.workoutPreferencesStore,
                purpose: purpose,
                definitionIdsInWorkout: definitionIdsInWorkout,
                allowsRepeats: allowsRepeats
            ),
            onAdd: onAdd
        )
    }
}
