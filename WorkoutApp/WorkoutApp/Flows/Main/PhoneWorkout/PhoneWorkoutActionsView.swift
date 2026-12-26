//
//  PhoneWorkoutActionsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneWorkoutActionsView
/// The bottom of the workout screen: the one big button, Log set, Skip or Resume, over the exercise list's.
struct PhoneWorkoutActionsView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel
    let isTyping: Bool
    let onLogSet: () -> Void

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    // MARK: - Body
    var body: some View {
        // Side by side on a sideways iPhone, where height is short.
        let layout = verticalSizeClass == .compact
            ? AnyLayout(HStackLayout(spacing: 12))
            : AnyLayout(VStackLayout(spacing: 8))

        layout {
            mainButton

            if !isTyping {
                Button(action: viewModel.handleExercisesTapped) {
                    Label(viewModel.exercisesTitle, systemImage: "list.bullet")
                        .appFont(.headline)
                        .lineLimit(1)
                        .foregroundStyle(.textAccent)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.exercises)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: - Private Views
    @ViewBuilder
    private var mainButton: some View {
        if viewModel.isPaused {
            Button("Resume", action: viewModel.handleResumeTapped)
                .buttonStyle(ButtonStyles.Filled(minHeight: 60))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.resume)
        } else if viewModel.isResting {
            Button("Skip", action: viewModel.handleSkipRestTapped)
                .buttonStyle(ButtonStyles.Filled(
                    foregroundColor: .textPrimary,
                    backgroundColor: .surface,
                    borderColor: .border,
                    minHeight: 60
                ))
                .accessibilityLabel("Skip rest")
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.skipRest)
        } else {
            Button("Log set", action: onLogSet)
                .buttonStyle(ButtonStyles.Filled(minHeight: 60))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.logSet)
        }
    }
}
