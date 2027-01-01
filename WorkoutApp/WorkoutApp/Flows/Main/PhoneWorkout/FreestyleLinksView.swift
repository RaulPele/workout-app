//
//  FreestyleLinksView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - FreestyleLinksView
/// What's under the big button of a freestyle workout: the exercise list, and moving on from this exercise or
/// ending when there's none.
struct FreestyleLinksView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel

    // MARK: - Body
    var body: some View {
        // Under each other when the text is too large to fit next to each other.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { links }
            VStack(spacing: 0) { links }
        }
        // Keeps the big button in its place when there are none.
        .frame(minHeight: 44)
    }

    // MARK: - Private Views
    @ViewBuilder
    private var links: some View {
        if !viewModel.exerciseItems.isEmpty {
            Button(viewModel.exercisesTitle, systemImage: "list.bullet", action: viewModel.handleExercisesTapped)
                .buttonStyle(WorkoutLinkButtonStyle())
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.exercises)
        }
        if !viewModel.isPaused {
            if viewModel.canMoveOn {
                Button(action: viewModel.handleNextExerciseTapped) {
                    HStack(spacing: 8) {
                        Text("Next exercise")
                        Image(systemName: "arrow.right")
                            .accessibilityHidden(true)
                    }
                }
                .buttonStyle(WorkoutLinkButtonStyle())
                .frame(maxWidth: .infinity)
                .disabled(!viewModel.canControl)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.nextExercise)
            } else if viewModel.needsExercise, viewModel.loggedSetCount > 0 {
                Button("End workout", action: viewModel.handleEndTapped)
                    .buttonStyle(WorkoutLinkButtonStyle(foregroundColor: .danger))
                    .frame(maxWidth: .infinity)
                    .disabled(!viewModel.canControl)
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.endWorkout)
            }
        }
    }
}
