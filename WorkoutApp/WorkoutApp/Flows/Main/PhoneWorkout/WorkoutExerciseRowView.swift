//
//  WorkoutExerciseRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutExerciseRowView
/// An exercise of the running workout: done, the current one, or one still to come, which "Do now" can move up.
struct WorkoutExerciseRowView: View {

    // MARK: - Properties
    let item: WorkoutExerciseItem
    /// `nil` when it can't be picked now.
    let onPick: (() -> Void)?
    /// `nil` when it can't be removed.
    var onRemove: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            HStack(spacing: 12) {
                marker
                    .frame(minWidth: 22)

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
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(item.accessibilityLabel)

            if item.state == .current || onPick != nil || onRemove != nil {
                HStack(spacing: 6) {
                    if item.state == .current {
                        PillView(text: "Now", style: .accent, isMonospaced: false)
                            .accessibilityHidden(true)
                    } else if let onPick {
                        Button("Do now", action: onPick)
                            .buttonStyle(WorkoutCapsuleButtonStyle())
                            .accessibilityLabel("Do \(item.exercise.name) now")
                    }
                    if let onRemove {
                        Button(action: onRemove) {
                            Label("Remove \(item.exercise.name)", systemImage: "trash")
                                .labelStyle(.iconOnly)
                                .appFont(.headline)
                                .foregroundStyle(.danger)
                                .padding(10)
                                .frame(minWidth: 44, minHeight: 44)
                                .background(Color.surfaceRaised, in: .circle)
                                .contentShape(.circle)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(minHeight: 46)
        .cardStyle(
            cornerRadius: CardStyle.compactCornerRadius,
            padding: EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 12)
        )
        .overlay {
            if item.state == .current {
                RoundedRectangle(cornerRadius: CardStyle.compactCornerRadius, style: .continuous)
                    .strokeBorder(Color.accent, lineWidth: 2)
            }
        }
    }

    // MARK: - Private Views
    @ViewBuilder
    private var marker: some View {
        if item.state == .done {
            Image(systemName: "checkmark")
                .appFont(.headline)
                .foregroundStyle(.success)
        } else {
            Text("\(item.position)")
                .appFont(.stat)
                .foregroundStyle(item.state == .current ? .accent : .textSecondary)
        }
    }
}
