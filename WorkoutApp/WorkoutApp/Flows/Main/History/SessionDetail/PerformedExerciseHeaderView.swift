//
//  PerformedExerciseHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - PerformedExerciseHeaderView
/// An exercise card's title with its sets and volume: on the trailing side when they fit,
/// below the name when they don't.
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
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .appFont(.title2)
                    .foregroundStyle(.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(summary)
                    .appFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
