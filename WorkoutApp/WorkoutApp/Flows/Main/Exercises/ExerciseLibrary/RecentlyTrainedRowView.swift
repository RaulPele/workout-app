//
//  RecentlyTrainedRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import SwiftUI

// MARK: - RecentlyTrainedRowView
/// A "Recently trained" row: name, muscles and equipment, a line through the latest sessions and
/// the best number ("96 kg", Est. 1RM). At accessibility sizes the number goes under the name and
/// the line is left out.
struct RecentlyTrainedRowView: View {

    // MARK: - Properties
    let exercise: RecentlyTrainedExercise

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// The number's column, so the lines of all rows end in one place.
    @ScaledMetric(relativeTo: .headline) private var valueWidth: CGFloat = 58

    private var summary: String {
        exercise.definition.detailSummary ?? "No muscles or equipment"
    }

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.definition.name)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text(summary)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)

                if dynamicTypeSize.isAccessibilitySize {
                    Text("\(exercise.valueLabel) \(exercise.valueText)")
                        .appFont(.caption)
                        .bold()
                        .monospacedDigit()
                        .foregroundStyle(.textPrimary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if !dynamicTypeSize.isAccessibilitySize {
                if exercise.trend.count >= 2 {
                    SparklineView(values: exercise.trend)
                        .frame(width: 56, height: 26)
                } else {
                    Color.clear
                        .frame(width: 56, height: 26)
                }

                VStack(alignment: .trailing, spacing: 1) {
                    Text(exercise.valueText)
                        .appFont(.headline)
                        .monospacedDigit()
                        .foregroundStyle(.textPrimary)
                        .contentTransition(.numericText())

                    Text(exercise.valueLabel)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                }
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: valueWidth, alignment: .trailing)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(minHeight: 64)
        // A fill of its own so the row lifts cleanly into a context menu preview.
        .background(Color.surface)
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(exercise.definition.name)
        .accessibilityValue("\(summary), \(exercise.spokenValue)")
    }
}

// MARK: - Previews
#Preview {
    let stats = WorkoutStats(sessions: SampleHistory.preview.sessions)
    let exercises = stats.exerciseHistories.prefix(4).map {
        RecentlyTrainedExercise(history: $0, libraryDefinition: nil)
    }

    RowsCardView(items: exercises) { exercise in
        RecentlyTrainedRowView(exercise: exercise)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
