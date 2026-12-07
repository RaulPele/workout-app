//
//  TemplateExerciseCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - TemplateExerciseCardView
/// A numbered exercise in the workout detail screen with its targets.
struct TemplateExerciseCardView: View {

    // MARK: - Properties
    let position: Int
    let exercise: Exercise

    // MARK: - Body
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text("\(position)")
                .appFont(.stat)
                .foregroundStyle(.accent)
                .frame(minWidth: 14)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise.name)
                        .appFont(.headline)
                        .foregroundStyle(.textPrimary)

                    if let summary = exercise.definition.detailSummary {
                        Text(summary)
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                    }
                }

                FlowLayout(spacing: 6) {
                    PillView(text: exercise.targetSummary)
                    PillView(text: exercise.restSummary, systemImage: "timer")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Exercise \(position): \(exercise.name), \(exercise.targetSummary), \(exercise.restSummary)")
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 10) {
        TemplateExerciseCardView(position: 1, exercise: .mockedBBBenchPress)
        TemplateExerciseCardView(position: 2, exercise: .mockedBBSquats)
    }
    .padding(.horizontal, 20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
