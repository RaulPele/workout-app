//
//  PhoneWorkoutHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneWorkoutHeaderView
/// The top of the workout screen: minimise, the workout's name over its time, pause or resume, and End.
struct PhoneWorkoutHeaderView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            Button("Minimise workout", systemImage: "chevron.down", action: viewModel.handleMinimizeTapped)
                .buttonStyle(.icon(.secondary))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.minimize)

            VStack(alignment: .leading, spacing: 0) {
                Text(viewModel.isPaused ? "Paused" : viewModel.workoutName)
                    .appFont(.caption)
                    .foregroundStyle(viewModel.isPaused ? .textAccent : .textSecondary)
                    .lineLimit(1)

                WorkoutClockView(
                    start: viewModel.clockStart,
                    isPaused: viewModel.isClockStopped,
                    elapsedTime: viewModel.elapsedTime
                )
                .appFont(.stat)
                .foregroundStyle(viewModel.lostSince == nil ? .textPrimary : .textSecondary)
                .lineLimit(1)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.elapsedTime)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if !viewModel.isOnWatch {
                HStack(spacing: 8) {
                    Button(
                        viewModel.isPaused ? "Resume workout" : "Pause workout",
                        systemImage: viewModel.isPaused ? "play.fill" : "pause.fill",
                        action: viewModel.handlePauseTapped
                    )
                    .buttonStyle(.icon(.secondary))
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.pause)

                    Button("End", action: viewModel.handleEndTapped)
                        .buttonStyle(WorkoutCapsuleButtonStyle(
                            foregroundColor: .danger,
                            backgroundColor: .surface,
                            borderColor: .border
                        ))
                        .accessibilityLabel("End workout")
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.end)
                }
            }
        }
        // Beyond this the name and time have no room left between the buttons.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
