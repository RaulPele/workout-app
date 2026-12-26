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
    let viewModel: PhoneWorkoutViewModel

    @Environment(\.dismiss) private var dismiss

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkoutSetsProgressView(
                    loggedSetCount: viewModel.loggedSetCount,
                    totalSetCount: viewModel.totalSetCount
                )

                VStack(spacing: 10) {
                    ForEach(viewModel.exerciseItems) { item in
                        WorkoutExerciseRowView(
                            item: item,
                            onPick: item.state == .later && viewModel.canSwap
                                ? { viewModel.handleExercisePicked(item.exercise) }
                                : nil
                        )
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
        .safeAreaInset(edge: .top) {
            WorkoutSheetHeaderView(title: "Exercises") { dismiss() }
                .background(Color.appBackground)
        }
    }
}
