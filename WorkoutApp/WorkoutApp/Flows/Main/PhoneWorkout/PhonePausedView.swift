//
//  PhonePausedView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhonePausedView
/// The paused workout: where it was left, dimmed, and that its time stands still.
struct PhonePausedView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    // MARK: - Body
    var body: some View {
        if verticalSizeClass == .compact {
            HStack(spacing: 24) {
                step
                    .frame(maxWidth: .infinity, alignment: .leading)
                paused
            }
        } else {
            VStack(alignment: .leading, spacing: 14) {
                step
                Spacer(minLength: 0)
                paused
                Spacer(minLength: 0)
            }
        }
    }

    // MARK: - Private Views
    private var step: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.exercise?.name ?? viewModel.workoutName)
                .appFont(.largeTitle)
                .foregroundStyle(.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            if !viewModel.needsExercise {
                Text(viewModel.isResting ? viewModel.nextSetText : viewModel.setText)
                    .appFont(.title)
                    .foregroundStyle(.textSecondary)

                SetSegmentsView(loggedSets: viewModel.loggedSets, plannedSetCount: viewModel.plannedSetCount)
            }
        }
        .opacity(0.45)
    }

    private var paused: some View {
        VStack(spacing: 8) {
            Text("Paused")
                .appFont(.display)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.paused)

            Text("Your time is stopped.")
                .appFont(.body)
                .foregroundStyle(.textSecondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}
