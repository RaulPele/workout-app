//
//  TemplateExerciseCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - TemplateExerciseCardView
/// A numbered exercise in the workout detail screen with its targets, and its best set from
/// the last time it was done ("Last 82.5 × 5").
struct TemplateExerciseCardView: View {

    // MARK: - Properties
    let position: Int
    let exercise: Exercise
    /// `nil` when the exercise has never been done, or until the sessions have loaded.
    var lastSet: ExerciseLastSet?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var accessibilityLabel: String {
        let base = "Exercise \(position): \(exercise.name), \(exercise.targetSummary), \(exercise.restSummary)"
        return lastSet.map { "\(base), \($0.spokenText)" } ?? base
    }

    // MARK: - Body
    var body: some View {
        // At accessibility sizes "Last …" goes under the name, which needs the whole width.
        let titleLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))

        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text("\(position)")
                .appFont(.stat)
                .foregroundStyle(.accent)
                .frame(minWidth: 14)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    titleLayout {
                        Text(exercise.name)
                            .appFont(.headline)
                            .foregroundStyle(.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if let lastSet {
                            Text(lastSet.text)
                                .appFont(.caption)
                                .monospacedDigit()
                                .foregroundStyle(.textSecondary)
                                .fixedSize(horizontal: !dynamicTypeSize.isAccessibilitySize, vertical: false)
                                .contentTransition(.numericText())
                        }
                    }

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
        .animation(.snappy, value: lastSet)
        .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }
}

// MARK: - Previews
#Preview {
    // Push Day's first exercise (weighted) and Pull Day's Pullups (bodyweight), from the sample
    // history; Squats has never been done there.
    let stats = WorkoutStats(sessions: SampleHistory.preview.sessions)
    let templates = SampleHistory.preview.templates
    let weighted = templates[0].exercises[0]
    let bodyweight = templates.flatMap(\.exercises).first { $0.definition.equipment == .bodyOnly } ?? weighted

    VStack(spacing: 10) {
        TemplateExerciseCardView(position: 1, exercise: weighted, lastSet: ExerciseLastSet(history: stats.history(for: weighted.definition)))
        TemplateExerciseCardView(position: 2, exercise: bodyweight, lastSet: ExerciseLastSet(history: stats.history(for: bodyweight.definition)))
        TemplateExerciseCardView(position: 3, exercise: .mockedBBSquats)
    }
    .padding(.horizontal, 20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
