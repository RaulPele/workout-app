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

    let definitionIdsInWorkout: Set<String>
    let onAdd: ([ExerciseDefinition]) -> Void

    // MARK: - Body
    var body: some View {
        ExercisePickerView(
            viewModel: ExercisePickerViewModel(
                libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                definitionIdsInWorkout: definitionIdsInWorkout
            ),
            onAdd: onAdd
        )
    }
}
