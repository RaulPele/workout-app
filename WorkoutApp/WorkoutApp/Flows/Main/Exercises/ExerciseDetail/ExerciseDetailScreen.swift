//
//  ExerciseDetailScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseDetailScreen
/// Resolves dependencies from the environment and shows Exercise detail. Stacks don't use it
/// directly: they push an `ExerciseDetailRoute` and apply `.exerciseDetailDestination()`.
struct ExerciseDetailScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer

    let definition: ExerciseDefinition

    // MARK: - Body
    var body: some View {
        ExerciseDetailView(
            viewModel: ExerciseDetailViewModel(
                definition: definition,
                statsService: dependencyContainer.workoutStatsService,
                libraryRepository: dependencyContainer.userExerciseLibraryRepository
            )
        )
    }
}
