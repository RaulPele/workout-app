//
//  SetTableView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - SetTableView
/// Logged sets as a compact table: set number, weight, reps with a PR badge, and est. 1RM. At
/// accessibility text sizes, where four columns and a badge don't fit, each set stacks instead.
struct SetTableView: View {

    // MARK: - Properties
    let rows: [SessionSetRow]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(rows) { row in
                    SetStackRowView(row: row)
                }
            }
        } else {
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
                    Text("Est. 1RM")
                        .appFont(.caption)
                        .gridColumnAlignment(.trailing)
                }
                .foregroundStyle(.textSecondary)
                .accessibilityHidden(true)

                // Each row reads as one sentence from its first cell, e.g. "Set 2: 82.5 kg,
                // 5 reps, personal record, estimated one-rep max 96 kg".
                ForEach(rows) { row in
                    GridRow {
                        Text("\(row.number)")
                            .foregroundStyle(.textSecondary)
                            .accessibilityLabel(row.accessibilityLabel)

                        Text(row.weightText)
                            .accessibilityHidden(true)

                        HStack(spacing: 6) {
                            Text(row.repsText)
                            if row.isPR {
                                PRBadgeView()
                            }
                        }
                        .accessibilityHidden(true)

                        Text(row.oneRepMaxText)
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(.textPrimary)
                }
            }
            .appFont(.body)
            .monospacedDigit()
        }
    }
}

// MARK: - Previews
#Preview {
    let sets = [
        PerformedSet(id: UUID(), set: .mockedBBBenchPress, reps: 6, weight: 77.5, restTime: 120),
        PerformedSet(id: UUID(), set: .mockedBBBenchPress, reps: 5, weight: 82.5, restTime: 150),
        PerformedSet(id: UUID(), set: .mockedBBBenchPress, reps: 15, weight: 50, restTime: 90),
        PerformedSet(id: UUID(), set: .mockedBBBenchPress, reps: 8, weight: 0, restTime: 0)
    ]
    let rows = sets.enumerated().map { index, performedSet in
        SessionSetRow(index: index, performedSet: performedSet, isPR: index == 1)
    }

    VStack(spacing: 14) {
        SetTableView(rows: rows)
            .cardStyle()
        SetTableView(rows: rows)
            .cardStyle()
            .dynamicTypeSize(.accessibility3)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
