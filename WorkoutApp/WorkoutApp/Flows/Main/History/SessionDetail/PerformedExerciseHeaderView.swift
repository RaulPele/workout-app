//
//  PerformedExerciseHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - PerformedExerciseHeaderView
/// An exercise card's title with its sets and volume and a chevron, since it opens the exercise's
/// progress: the summary on the trailing side when it fits, below the name when it doesn't.
struct PerformedExerciseHeaderView: View {

    // MARK: - Properties
    let name: String
    /// "4 sets · 1,743 kg"
    let summary: String

    // MARK: - Body
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(name)
                    .appFont(.title2)
                    .foregroundStyle(.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(summary)
                    .appFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)

                ExerciseHeaderChevronView()
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(name)
                        .appFont(.title2)
                        .foregroundStyle(.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ExerciseHeaderChevronView()
                }

                Text(summary)
                    .appFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        PerformedExerciseHeaderView(name: "Barbell Bench Press – Medium Grip", summary: "4 sets · 1,743 kg")
            .cardStyle()
        PerformedExerciseHeaderView(name: "Pullups", summary: "3 sets")
            .cardStyle()
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
