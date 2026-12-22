//
//  ControlsView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 11.05.2023.
//

import SwiftUI

struct ControlsView: View {

    // MARK: - Properties
    @Environment(WorkoutManager.self) private var workoutManager

    // MARK: - Body
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                controlButton(
                    icon: "xmark",
                    label: "End",
                    color: .red,
                    accessibilityID: WatchAccessibilityID.Controls.end
                ) {
                    workoutManager.endWorkout()
                }

                controlButton(
                    icon: workoutManager.running ? "pause" : "play",
                    label: workoutManager.running ? "Pause" : "Resume",
                    color: .yellow,
                    accessibilityID: workoutManager.running ? WatchAccessibilityID.Controls.pause : WatchAccessibilityID.Controls.resume
                ) {
                    workoutManager.togglePauseWorkout()
                }
            }
        }
        .frame(maxHeight: .infinity)
        .scenePadding()
    }

    // MARK: - Private Methods
    @ViewBuilder
    private func controlButton(
        icon: String,
        label: String,
        color: Color,
        accessibilityID: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 6) {
            Button(action: action) {
                Image(systemName: icon)
                    .font(.title2)
            }
            .tint(color)
            .accessibilityIdentifier(accessibilityID)

            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
