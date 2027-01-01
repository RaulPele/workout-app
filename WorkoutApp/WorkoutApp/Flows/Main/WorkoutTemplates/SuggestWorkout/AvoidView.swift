//
//  AvoidView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - AvoidView
/// Sore areas and kinds of exercise to leave out. Applies as you tap; Back is enough.
struct AvoidView: View {

    // MARK: - Properties
    let viewModel: SuggestWorkoutViewModel

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ChipSelectionSectionView(
                    title: "Sore or injured",
                    subtitle: "Leaves out exercises that load them",
                    options: WorkoutAvoidance.soreAreas,
                    label: \.displayName,
                    isSelected: viewModel.choices.avoiding.contains,
                    onToggle: viewModel.handleAvoidanceTapped
                )

                ChipSelectionSectionView(
                    title: "Kinds of exercise",
                    subtitle: "Leaves these out completely",
                    options: WorkoutAvoidance.kindsOfExercise,
                    label: \.displayName,
                    isSelected: viewModel.choices.avoiding.contains,
                    onToggle: viewModel.handleAvoidanceTapped
                )

                Text("Kept for next time, until you change it. This isn't medical advice. If something hurts, ask a doctor.")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground)
        .navigationTitle("Avoid")
        .navigationBarTitleDisplayMode(.inline)
    }
}
