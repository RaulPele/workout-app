//
//  ExerciseRowAccessoryView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ExerciseRowAccessoryView
/// The trailing end of an `ExerciseRowView`: a chevron, a swap icon, a round checkbox or an "In workout" tag.
struct ExerciseRowAccessoryView: View {

    // MARK: - Properties
    let accessory: ExerciseRowView.Accessory

    @ScaledMetric(relativeTo: .body) private var checkboxSize: CGFloat = 26

    // MARK: - Body
    var body: some View {
        switch accessory {
        case .none:
            EmptyView()
        case .chevron:
            Image(systemName: "chevron.right")
                .appFont(.body)
                .foregroundStyle(.textSecondary)
                .accessibilityHidden(true)
        case .swap:
            Image(systemName: "arrow.up.arrow.down")
                .appFont(.headline)
                .foregroundStyle(.accent)
                .accessibilityHidden(true)
        case .selection(let isSelected):
            ZStack {
                Circle()
                    .strokeBorder(Color.borderDashed, lineWidth: 2)
                    .opacity(isSelected ? 0 : 1)

                if isSelected {
                    Circle()
                        .fill(Color.accent)
                        .overlay {
                            Image(systemName: "checkmark")
                                .appFont(.caption)
                                .bold()
                                .foregroundStyle(.textOnAccent)
                        }
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: checkboxSize, height: checkboxSize)
            .accessibilityHidden(true)
        case .inWorkout:
            Text("In workout")
                .appFont(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.textSecondary)
                .padding(.horizontal, 10)
                .frame(minHeight: 26)
                .background(Color.surfaceRaised, in: .capsule)
        }
    }
}
