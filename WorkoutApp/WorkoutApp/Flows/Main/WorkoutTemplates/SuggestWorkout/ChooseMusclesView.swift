//
//  ChooseMusclesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ChooseMusclesView
/// Any muscles, in place of a ready-made choice. Applies as you tap; Back is enough.
struct ChooseMusclesView: View {

    // MARK: - Properties
    let viewModel: SuggestWorkoutViewModel

    // MARK: - Body
    var body: some View {
        ScrollView {
            ChipSelectionSectionView(
                title: "Muscles",
                subtitle: "Pick as many as you like",
                options: SuggestWorkoutViewModel.muscleChoices,
                label: \.displayName,
                isSelected: viewModel.pickedMuscles.contains,
                onToggle: viewModel.handleMuscleTapped
            )
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground)
        .navigationTitle("Choose Muscles")
        .navigationBarTitleDisplayMode(.inline)
    }
}
