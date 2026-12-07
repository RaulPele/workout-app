//
//  EditableExerciseCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - EditableExerciseCardView
/// An exercise in the workout editor. Collapsed it shows the targets; tapping expands it in place
/// to edit sets, reps and rest. The leading handle drags it within a `ReorderableVStack`.
struct EditableExerciseCardView: View {

    // MARK: - Layout
    private static let collapsedPadding = EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 4)
    private static let expandedPadding = EdgeInsets(top: 8, leading: 12, bottom: 10, trailing: 12)

    // MARK: - Properties
    @Binding var draft: ExerciseDraft
    /// The exercise's 1-based number in the workout.
    let position: Int
    let isExpanded: Bool
    let onToggle: () -> Void
    let onRemove: () -> Void

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ReorderHandleView()

                Button(action: onToggle) {
                    EditableExerciseHeaderView(draft: draft, position: position, isExpanded: isExpanded)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(draft.definition.name), \(draft.exercise.targetSummary), \(draft.exercise.restSummary)")
                .accessibilityHint(isExpanded ? "Collapses the targets" : "Edits sets, reps and rest")
            }

            if isExpanded {
                ExerciseTargetsEditorView(draft: $draft, onRemove: onRemove)
            }
        }
        .cardStyle(
            cornerRadius: CardStyle.compactCornerRadius,
            padding: isExpanded ? Self.expandedPadding : Self.collapsedPadding
        )
        .overlay {
            RoundedRectangle(cornerRadius: CardStyle.compactCornerRadius, style: .continuous)
                .strokeBorder(Color.accent.opacity(isExpanded ? 0.6 : 0), lineWidth: 1.5)
        }
        .accessibilityAction(named: "Remove from Workout", onRemove)
    }
}

// MARK: - ReorderHandleView
/// The grip that drags a card within a `ReorderableVStack`. VoiceOver reorders with the
/// stack's own actions, so the grip is hidden from it.
private struct ReorderHandleView: View {
    var body: some View {
        Image(systemName: "line.3.horizontal")
            .appFont(.headline)
            .foregroundStyle(.textSecondary)
            .frame(width: 24, height: 44)
            .contentShape(.rect)
            .reorderDragHandle()
            .accessibilityHidden(true)
    }
}

// MARK: - EditableExerciseHeaderView
/// The tappable top row of an editor card: number, name, then the targets when collapsed or the
/// muscles and equipment when expanded, and a chevron.
private struct EditableExerciseHeaderView: View {

    // MARK: - Properties
    let draft: ExerciseDraft
    let position: Int
    let isExpanded: Bool

    // MARK: - Body
    var body: some View {
        HStack(spacing: 8) {
            Text("\(position)")
                .appFont(.stat)
                .foregroundStyle(.accent)
                .frame(minWidth: 12)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: isExpanded ? 2 : 6) {
                Text(draft.definition.name)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                    .multilineTextAlignment(.leading)

                if isExpanded {
                    if let summary = draft.definition.detailSummary {
                        Text(summary)
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                    }
                } else {
                    FlowLayout(spacing: 6) {
                        PillView(text: draft.exercise.targetSummary)
                        PillView(text: TimeInterval(draft.restSeconds).restFormatted, systemImage: "timer")
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.down")
                .appFont(.headline)
                .foregroundStyle(.textSecondary)
                .rotationEffect(.degrees(isExpanded ? 180 : 0))
                .frame(width: 44, height: 44)
        }
        .contentShape(.rect)
    }
}

// MARK: - ExerciseTargetsEditorView
/// The expanded part of an editor card: sets, reps and rest steppers and the Remove button.
private struct ExerciseTargetsEditorView: View {

    // MARK: - Properties
    @Binding var draft: ExerciseDraft
    let onRemove: () -> Void

    // MARK: - Body
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                StepperField(label: "Sets", value: $draft.sets, range: 1...20)
                StepperField(label: "Reps", value: $draft.reps, range: 1...100)
            }

            StepperField(
                label: "Rest",
                value: $draft.restSeconds,
                range: 0...600,
                step: 15,
                formatValue: { TimeInterval($0).restFormatted }
            )

            Button(role: .destructive, action: onRemove) {
                Label("Remove from Workout", systemImage: "trash")
                    .fontWeight(.semibold)
                    .appFont(.body)
                    .foregroundStyle(.danger)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Previews
#Preview {
    @Previewable @State var draft = ExerciseDraft(exercise: .mockedBBBenchPress)
    @Previewable @State var isExpanded = true

    VStack(spacing: 10) {
        EditableExerciseCardView(draft: $draft, position: 1, isExpanded: isExpanded, onToggle: { isExpanded.toggle() }, onRemove: {})
        EditableExerciseCardView(draft: .constant(ExerciseDraft(exercise: .mockedBBSquats)), position: 2, isExpanded: false, onToggle: {}, onRemove: {})
    }
    .padding(.horizontal, 20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
