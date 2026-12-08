//
//  SetTableView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - SetTableView
/// Logged sets as a compact table: set number, weight, reps and the rest that followed.
struct SetTableView: View {

    // MARK: - Properties
    let sets: [PerformedSet]

    // MARK: - Body
    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
            GridRow {
                Text("Set")
                    .appFont(.caption)
                    .frame(minWidth: 24, alignment: .leading)
                Text("Weight")
                    .appFont(.caption)
                    .frame(minWidth: 72, alignment: .leading)
                Text("Reps")
                    .appFont(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Rest")
                    .appFont(.caption)
                    .gridColumnAlignment(.trailing)
            }
            .foregroundStyle(.textSecondary)

            // Offsets, not set ids: a set logged twice can share an id.
            ForEach(sets.enumerated(), id: \.offset) { index, performedSet in
                GridRow {
                    Text("\(index + 1)")
                        .foregroundStyle(.textSecondary)
                    Text(Self.weightText(for: performedSet))
                    Text("\(performedSet.reps)")
                    Text(Self.restText(for: performedSet, isLast: index == sets.count - 1))
                        .foregroundStyle(.textSecondary)
                }
                .foregroundStyle(.textPrimary)
            }
        }
        .appFont(.body)
        .monospacedDigit()
    }

    // MARK: - Formatting
    /// "77.5 kg", or a dash for a bodyweight set.
    static func weightText(for performedSet: PerformedSet) -> String {
        performedSet.weight > 0 ? performedSet.weight.kilogramsFormatted : "–"
    }

    /// The rest after a set, e.g. "2:00"; a dash after the last set or when none was timed.
    static func restText(for performedSet: PerformedSet, isLast: Bool) -> String {
        isLast || performedSet.restTime <= 0 ? "–" : performedSet.restTime.restFormatted
    }
}
