//
//  MuscleGroupStackedRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - MuscleGroupStackedRowView
/// A row of "Sets by muscle group" at accessibility text sizes: the name and count on one line,
/// the bar under them at full width.
struct MuscleGroupStackedRowView: View {

    // MARK: - Properties
    let group: MuscleGroupSetCount
    let fraction: Double

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(group.category.title)
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(group.setCount.formatted())
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .foregroundStyle(.textPrimary)
            }
            .appFont(.caption)

            MuscleGroupBarView(fraction: fraction)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(group.accessibilityText)
    }
}
