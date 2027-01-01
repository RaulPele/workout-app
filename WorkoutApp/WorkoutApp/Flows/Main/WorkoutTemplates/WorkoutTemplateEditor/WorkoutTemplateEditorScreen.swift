//
//  WorkoutTemplateEditorScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - WorkoutTemplateEditorScreen
/// Resolves dependencies from the environment and shows the workout editor.
/// Present it with `fullScreenCover`: building a workout is a long, multistep task.
struct WorkoutTemplateEditorScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer

    var workout: Workout?
    /// A session's plan, to make a new workout from.
    var plan: Workout?
    var onSaved: () -> Void = {}

    // MARK: - Body
    var body: some View {
        WorkoutTemplateEditorView(
            viewModel: WorkoutTemplateEditorViewModel(
                workoutRepository: dependencyContainer.workoutTemplateRepository,
                workout: workout,
                plan: plan
            ),
            onSaved: onSaved
        )
    }
}
