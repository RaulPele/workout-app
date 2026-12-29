//
//  NewWorkoutCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - NewWorkoutCardView
/// The card above the workouts on the Workouts tab: start a freestyle workout, or get one suggested.
struct NewWorkoutCardView: View {

    // MARK: - Properties
    /// `nil` while a workout is running.
    let onStartFreestyle: (() -> Void)?
    let onSuggest: () -> Void

    // MARK: - Body
    var body: some View {
        VStack(spacing: 0) {
            if let onStartFreestyle {
                StartFreestyleHeaderView(onStart: onStartFreestyle)

                Rectangle()
                    .fill(Color.border)
                    .frame(height: 1)
                    .accessibilityHidden(true)
            }

            Button(action: onSuggest) {
                HStack(spacing: 10) {
                    Image(systemName: "slider.horizontal.3")
                        .appFont(.headline)
                        .foregroundStyle(.accent)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Suggest a Workout")
                            .appFont(.headline)
                            .foregroundStyle(.textPrimary)
                        Text("Choose muscles and time, get a draft")
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.right")
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                        .accessibilityHidden(true)
                }
                .padding(.leading, 16)
                .padding(.trailing, 14)
                .padding(.vertical, 10)
                .frame(minHeight: 60)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .cardStyle(padding: EdgeInsets())
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 10) {
        NewWorkoutCardView(onStartFreestyle: {}, onSuggest: {})
        NewWorkoutCardView(onStartFreestyle: nil, onSuggest: {})
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
