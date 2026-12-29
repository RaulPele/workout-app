//
//  WorkoutTemplateEditorScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - WorkoutTemplateEditorScreen
/// Resolves dependencies from the environment and shows the workout editor, with its own navigation stack.
/// Present it with `fullScreenCover`: building a workout is a long, multistep task.
struct WorkoutTemplateEditorScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer

    var workout: Workout?

    // MARK: - Body
    var body: some View {
        NavigationStack {
            WorkoutTemplateEditorView(
                viewModel: WorkoutTemplateEditorViewModel(
                    workoutRepository: dependencyContainer.workoutTemplateRepository,
                    source: workout.map(WorkoutEditorSource.saved) ?? .empty
                )
            )
        }
    }
}
