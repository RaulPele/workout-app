//
//  WorkoutTemplateCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 30.05.2023.
//

import SwiftUI

// MARK: - WorkoutTemplateCardView
/// A workout template as a card: its name, counts and the first few exercises.
struct WorkoutTemplateCardView: View {

    // MARK: - Properties
    let workout: Workout

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(workout.name)
                .appFont(.title)
                .foregroundStyle(.textPrimary)
                .lineLimit(2)

            Text(workout.countsSummary)
                .monospacedDigit()
                .appFont(.body)
                .foregroundStyle(.textPrimary)

            if !workout.exercises.isEmpty {
                Text(workout.exercisePreview())
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .lineLimit(1)
            }
        }
        .multilineTextAlignment(.leading)
        .cardStyle(padding: CardStyle.rowPadding)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 10) {
        WorkoutTemplateCardView(workout: .mockedWorkoutTemplate)
        WorkoutTemplateCardView(workout: .mockedWorkoutTemplate2())
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
