//
//  SwappedExerciseCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SwappedExerciseCardView
/// The exercise that's about to be swapped, with its targets.
struct SwappedExerciseCardView: View {

    // MARK: - Properties
    let exercise: Exercise
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                ExerciseDetailLineView(definition: exercise.definition, isYours: false, listedMuscle: nil)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            PillView(text: exercise.targetSummary)
        }
        .cardStyle(
            cornerRadius: CardStyle.compactCornerRadius,
            padding: EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
        )
        .accessibilityElement(children: .combine)
    }
}
