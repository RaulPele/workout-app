//
//  LogSetContent.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - LogSetContent
/// The reps and weight fields above Save set.
struct LogSetContent: View {

    // MARK: - Field
    enum Field {
        case reps
        case weight
    }

    // MARK: - Properties
    @Bindable var viewModel: ExerciseTrackingViewModel
    @FocusState.Binding var focusedField: Field?
    let showsHint: Bool

    // MARK: - Body
    var body: some View {
        VStack(spacing: 4) {
            LogSetField(
                name: "Reps",
                unit: "reps",
                value: $viewModel.currentReps,
                range: ExerciseTrackingViewModel.repsRange,
                step: ExerciseTrackingViewModel.repsStep,
                isFocused: focusedField == .reps
            )
            .focused($focusedField, equals: .reps)
            .accessibilityIdentifier(WatchAccessibilityID.LogSet.reps)

            LogSetField(
                name: "Weight",
                unit: "kg",
                value: $viewModel.currentWeight,
                range: ExerciseTrackingViewModel.weightRange,
                step: ExerciseTrackingViewModel.weightStep,
                isFocused: focusedField == .weight
            )
            .focused($focusedField, equals: .weight)
            .accessibilityIdentifier(WatchAccessibilityID.LogSet.weight)

            if showsHint {
                Text("Turn the Crown to adjust")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxHeight: .infinity)
                    .accessibilityHidden(true)
            }

            Button("Save set", action: viewModel.saveSet)
                .buttonStyle(.primaryAction)
                .handGestureShortcut(.primaryAction)
                .accessibilityIdentifier(WatchAccessibilityID.LogSet.save)
        }
        .scenePadding(.horizontal)
    }
}
