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

    /// The workout to edit.
    var workout: Workout?
    /// A session's plan, to make a new workout from.
    var plan: Workout?

    private var source: WorkoutEditorSource {
        if let workout { return .saved(workout) }
        if let plan { return .sessionPlan(plan) }
        return .empty
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            WorkoutTemplateEditorView(
                viewModel: WorkoutTemplateEditorViewModel(
                    workoutRepository: dependencyContainer.workoutTemplateRepository,
                    source: source
                )
            )
        }
    }
}
