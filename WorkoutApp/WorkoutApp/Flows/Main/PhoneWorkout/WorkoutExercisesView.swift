//
//  WorkoutExercisesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutExercisesView
/// The running workout's exercises, in a sheet: what's done, what's now and what's next. Another one can be
/// done first, as long as the current one has no sets.
struct WorkoutExercisesView: View {

    // MARK: - Properties
    @Bindable var viewModel: PhoneWorkoutViewModel

    @Environment(\.dismiss) private var dismiss

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if !viewModel.isFreestyle {
                    WorkoutSetsProgressView(
                        loggedSetCount: viewModel.loggedSetCount,
                        totalSetCount: viewModel.totalSetCount
                    )
                }

                VStack(spacing: 10) {
                    ForEach(viewModel.exerciseItems) { item in
                        WorkoutExerciseRowView(
                            item: item,
                            onPick: viewModel.canPick(item)
                                ? { viewModel.handleExercisePicked(item.exercise) }
                                : nil,
                            onRemove: viewModel.canRemove(item)
                                ? { viewModel.handleRemoveTapped(item.exercise) }
                                : nil
                        )
                    }

                    if viewModel.isFreestyle {
                        DashedActionCard(
                            title: "Add exercise",
                            cornerRadius: CardStyle.compactCornerRadius,
                            action: viewModel.handleAddExercisesToListTapped
                        )
                        .disabled(!viewModel.canControl)
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.addExerciseToList)
                    }
                }

                if let footnote = viewModel.exercisesFootnote {
                    Text(footnote)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .animation(.snappy, value: viewModel.exerciseItems)
        .fullScreenCover(isPresented: $viewModel.isAddingExercisesToList) {
            FreestyleExercisePickerView(viewModel: viewModel)
        }
        .safeAreaInset(edge: .top) {
            WorkoutSheetHeaderView(title: "Exercises") { dismiss() }
                .background(Color.appBackground)
        }
    }
}
