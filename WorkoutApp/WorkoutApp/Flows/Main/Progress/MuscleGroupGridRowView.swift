//
//  MuscleGroupGridRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - MuscleGroupGridRowView
/// A row of "Sets by muscle group" in its `Grid`: the group's name, its bar and its set count.
/// VoiceOver reads the row from the name: "Chest, 68 sets".
struct MuscleGroupGridRowView: View {

    // MARK: - Properties
    let group: MuscleGroupSetCount
    let fraction: Double

    // MARK: - Body
    var body: some View {
        GridRow {
            Text(group.category.title)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
                .accessibilityLabel(group.accessibilityText)

            MuscleGroupBarView(fraction: fraction)

            Text(group.setCount.formatted())
                .appFont(.caption)
                .fontWeight(.semibold)
                .monospacedDigit()
                .foregroundStyle(.textPrimary)
                .contentTransition(.numericText())
                .gridColumnAlignment(.trailing)
                .accessibilityHidden(true)
        }
    }
}
