//
//  FreestyleDoneCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - FreestyleDoneCardView
/// The exercises done so far in a freestyle workout, between two of them.
struct FreestyleDoneCardView: View {

    // MARK: - Properties
    /// "2 exercises · 8 sets"
    let summary: String
    let items: [WorkoutExerciseItem]

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    title
                    Spacer(minLength: 0)
                    count
                }
                VStack(alignment: .leading, spacing: 2) {
                    title
                    count
                }
            }
            .padding(EdgeInsets(top: 14, leading: 16, bottom: 12, trailing: 16))

            ForEach(items) { item in
                Rectangle()
                    .fill(Color.border)
                    .frame(height: 1)
                    .accessibilityHidden(true)
                HStack(spacing: 12) {
                    Image(systemName: "checkmark")
                        .appFont(.headline)
                        .foregroundStyle(.success)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.exercise.name)
                            .appFont(.headline)
                            .foregroundStyle(.textPrimary)
                        Text(item.detail)
                            .appFont(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minHeight: 60)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(item.accessibilityLabel)
            }
        }
        .cardStyle(padding: EdgeInsets())
    }

    // MARK: - Private Views
    private var title: some View {
        Text("Done so far")
            .appFont(.title2)
            .foregroundStyle(.textPrimary)
            .accessibilityAddTraits(.isHeader)
    }

    private var count: some View {
        Text(summary)
            .appFont(.caption)
            .monospacedDigit()
            .foregroundStyle(.textSecondary)
    }
}
