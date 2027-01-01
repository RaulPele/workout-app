//
//  FirstWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - FirstWorkoutView
/// The Workouts tab without workouts: get one suggested, build one, or start without a plan.
struct FirstWorkoutView: View {

    // MARK: - Properties
    let onSuggest: () -> Void
    let onNewWorkout: () -> Void
    /// `nil` while a workout is running.
    let onStartFreestyle: (() -> Void)?

    // MARK: - Body
    var body: some View {
        let otherActions = Group {
            Button("New Workout", action: onNewWorkout)
            if let onStartFreestyle {
                Button("Start Freestyle", action: onStartFreestyle)
            }
        }
        .buttonStyle(ButtonStyles.Filled(
            foregroundColor: .textPrimary,
            backgroundColor: .surface,
            borderColor: .border
        ))

        VStack(spacing: 20) {
            EmptyStateIconView(systemImage: "dumbbell")

            VStack(spacing: 6) {
                Text("Build your first workout")
                    .appFont(.title)
                    .foregroundStyle(.textPrimary)

                Text("Say what you want to train and get one to start from, or pick the exercises yourself.")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)

            VStack(spacing: 10) {
                Button("Suggest a Workout", action: onSuggest)
                    .buttonStyle(.filled)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { otherActions.lineLimit(1) }
                    VStack(spacing: 10) { otherActions }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
    }
}

// MARK: - Previews
#Preview {
    FirstWorkoutView(onSuggest: {}, onNewWorkout: {}, onStartFreestyle: {})
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
