//
//  PhoneWorkoutActionsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneWorkoutActionsView
/// The bottom of the workout screen: the one big button, Log set, Skip or Resume, over the exercise list's. With
/// the workout on the Watch, the big button also says that the Watch has yet to confirm what was asked.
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
                .disabled(!viewModel.canControl)

            if !isTyping {
                if viewModel.lostSince != nil {
                    Text("Reconnects by itself when your Watch is near.")
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(.center)
                        .frame(minHeight: 44)
                } else if viewModel.isFreestyle {
                    FreestyleLinksView(viewModel: viewModel)
                } else {
                    Button(viewModel.exercisesTitle, systemImage: "list.bullet", action: viewModel.handleExercisesTapped)
                        .buttonStyle(WorkoutLinkButtonStyle())
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.exercises)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: - Private Views
    @ViewBuilder
    private var mainButton: some View {
        if viewModel.isSending {
            Button {} label: {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(.textSecondary)
                    Text("Sending to your Watch…")
                        .foregroundStyle(.textSecondary)
                }
            }
            .buttonStyle(ButtonStyles.Filled(minHeight: 60))
            .accessibilityIdentifier(PhoneWorkoutAccessibilityID.sending)
        } else if viewModel.isPaused {
            Button(viewModel.canTryAgain ? "Try again" : "Resume", action: viewModel.handleResumeTapped)
                .buttonStyle(ButtonStyles.Filled(minHeight: 60))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.resume)
        } else if viewModel.isResting {
            Button(viewModel.canTryAgain ? "Try again" : "Skip", action: viewModel.handleSkipRestTapped)
                .buttonStyle(ButtonStyles.Filled(
                    foregroundColor: .textPrimary,
                    backgroundColor: .surface,
                    borderColor: .border,
                    minHeight: 60
                ))
                .accessibilityLabel(viewModel.canTryAgain ? "Try again to skip the rest" : "Skip rest")
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.skipRest)
        } else if viewModel.needsExercise {
            Button("Add exercise", action: viewModel.handleAddExercisesTapped)
                .buttonStyle(ButtonStyles.Filled(minHeight: 60))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.addExercise)
        } else {
            Button(viewModel.canTryAgain ? "Try again" : "Log set", action: onLogSet)
                .buttonStyle(ButtonStyles.Filled(minHeight: 60))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.logSet)
        }
    }
}
