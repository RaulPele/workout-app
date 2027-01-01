//
//  ExerciseEditorScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExerciseEditorScreen
/// Resolves dependencies from the environment and shows the exercise editor.
/// Present it with `fullScreenCover`, like the workout editor.
struct ExerciseEditorScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer

    var definition: ExerciseDefinition?
    /// Filled in for a new exercise.
    var newName = ""
    var onSaved: (ExerciseDefinition) -> Void = { _ in }

    // MARK: - Body
    var body: some View {
        ExerciseEditorView(
            viewModel: ExerciseEditorViewModel(
                libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                workoutRepository: dependencyContainer.workoutTemplateRepository,
                definition: definition,
                newName: newName
            ),
            onSaved: onSaved
        )
    }
}
