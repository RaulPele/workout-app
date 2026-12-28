//
//  FreestyleBetweenView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - FreestyleBetweenView
/// A freestyle workout with no exercise to do: just started, or done with everything that was added.
struct FreestyleBetweenView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel

    private var doneItems: [WorkoutExerciseItem] {
        viewModel.exerciseItems.filter { $0.state == .done }
    }

    // MARK: - Body
    var body: some View {
        if doneItems.isEmpty {
            EmptyStateView(
                title: "Add your first exercise",
                message: "Pick one, or a few to line up.",
                systemImage: "dumbbell"
            )
        } else {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("What’s next?")
                        .appFont(.largeTitle)
                        .foregroundStyle(.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.betweenTitle)
                    Text("Add an exercise, or end the workout.")
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                }

                FreestyleDoneCardView(summary: viewModel.doneSummary, items: doneItems)
            }
            .padding(.top, 8)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}
