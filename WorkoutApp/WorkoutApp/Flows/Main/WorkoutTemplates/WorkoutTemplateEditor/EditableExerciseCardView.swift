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
    let onSwap: () -> Void
    let onRemove: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        // With large text the header goes under the handle too, so the handle lies on top of it.
        let headerLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(ZStackLayout(alignment: .topLeading))
            : AnyLayout(HStackLayout(spacing: 8))

        VStack(alignment: .leading, spacing: 10) {
            headerLayout {
                ReorderHandleView()
                    .zIndex(1)

                Button(action: onToggle) {
                    EditableExerciseHeaderView(draft: draft, position: position, isExpanded: isExpanded)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(draft.definition.name), \(draft.exercise.targetSummary), \(draft.exercise.restSummary)")
                .accessibilityHint(isExpanded ? "Collapses the targets" : "Edits sets, reps and rest")
            }

            if isExpanded {
                ExerciseTargetsEditorView(draft: $draft, onSwap: onSwap, onRemove: onRemove)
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
        .accessibilityAction(named: "Swap Exercise", onSwap)
        .accessibilityAction(named: "Remove from Workout", onRemove)
    }
}

// MARK: - ReorderHandleView
/// The grip that drags a card within a `ReorderableVStack`. VoiceOver reorders with the
/// stack's own actions, so the grip is hidden from it.
private struct ReorderHandleView: View {

    // MARK: - Properties
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        Image(systemName: "line.3.horizontal")
            .appFont(.headline)
            .foregroundStyle(.textSecondary)
            .frame(width: Self.width(at: dynamicTypeSize), height: 44)
            .contentShape(.rect)
            .reorderDragHandle()
            .accessibilityHidden(true)
    }

    // MARK: - Methods
    /// Wide enough for the grip, which grows with the text.
    static func width(at dynamicTypeSize: DynamicTypeSize) -> CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 48 : 24
    }
}

// MARK: - EditableExerciseHeaderView
/// The tappable top row of an editor card: number, name, then the targets when collapsed or the
/// muscles and equipment when expanded, and a chevron. At accessibility text sizes the name and what's
/// under it go below the number and get the card's whole width.
private struct EditableExerciseHeaderView: View {

    // MARK: - Properties
    let draft: ExerciseDraft
    let position: Int
    let isExpanded: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let number = Text("\(position)")
            .appFont(.stat)
            .foregroundStyle(.accent)
            .frame(minWidth: 12)
            .accessibilityHidden(true)

        let chevron = Image(systemName: "chevron.down")
            .appFont(.headline)
            .foregroundStyle(.textSecondary)
            .rotationEffect(.degrees(isExpanded ? 180 : 0))
            .frame(width: 44, height: 44)

        let details = VStack(alignment: .leading, spacing: isExpanded ? 2 : 6) {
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

        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 0) {
                        number
                        Spacer()
                        chevron
                    }
                    // Next to the handle.
                    .padding(.leading, ReorderHandleView.width(at: dynamicTypeSize) + 8)

                    details
                }
            } else {
                HStack(spacing: 8) {
                    number
                    details
                    chevron
                }
            }
        }
        .contentShape(.rect)
    }
}

// MARK: - ExerciseTargetsEditorView
/// The expanded part of an editor card: sets, reps and rest steppers, and the Swap and Remove buttons.
private struct ExerciseTargetsEditorView: View {

    // MARK: - Properties
    @Binding var draft: ExerciseDraft
    let onSwap: () -> Void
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

            Button(action: onSwap) {
                Label {
                    Text("Swap Exercise")
                } icon: {
                    Image(systemName: "arrow.up.arrow.down")
                        .foregroundStyle(.accent)
                }
            }
            .buttonStyle(ButtonStyles.Filled(
                foregroundColor: .textPrimary,
                backgroundColor: .surfaceRaised,
                borderColor: .border,
                minHeight: 48
            ))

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
        EditableExerciseCardView(draft: $draft, position: 1, isExpanded: isExpanded, onToggle: { isExpanded.toggle() }, onSwap: {}, onRemove: {})
        EditableExerciseCardView(draft: .constant(ExerciseDraft(exercise: .mockedBBSquats)), position: 2, isExpanded: false, onToggle: {}, onSwap: {}, onRemove: {})
    }
    .padding(.horizontal, 20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
