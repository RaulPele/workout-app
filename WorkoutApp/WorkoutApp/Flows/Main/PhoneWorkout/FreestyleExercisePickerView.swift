//
//  FreestyleExercisePickerView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - FreestyleExercisePickerView
/// Adds exercises to a running freestyle workout: the workout editor's picker, full screen, with Close.
struct FreestyleExercisePickerView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel
    @Environment(\.dismiss) private var dismiss

    // MARK: - Body
    var body: some View {
        NavigationStack {
            ExercisePickerScreen(
                definitionIdsInWorkout: viewModel.definitionIDsInWorkout,
                allowsRepeats: false,
                onAdd: viewModel.handleExercisesAdded
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
    }
}
