//
//  ExerciseRecentSessionsCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseRecentSessionsCardView
/// "Recent sessions": a table of Date, Top set (with a PR badge) and est. 1RM, newest first.
/// At accessibility text sizes each session becomes a short stack instead of a table row.
struct ExerciseRecentSessionsCardView: View {

    // MARK: - Properties
    let rows: [ExerciseRecentSessionRow]
    /// The last column's title, e.g. "Est. 1RM" or "Total reps".
    let valueTitle: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CardHeaderView(title: "Recent sessions")

            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(rows) { row in
                        ExerciseRecentSessionStackView(row: row, valueTitle: valueTitle)
                    }
                }
            } else {
                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                    GridRow {
                        Text("Date")
                            .appFont(.caption)
                        Text("Top set")
                            .appFont(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(valueTitle)
                            .appFont(.caption)
                            .gridColumnAlignment(.trailing)
                    }
                    .foregroundStyle(.textSecondary)
                    .accessibilityHidden(true)

                    ForEach(rows) { row in
                        GridRow {
                            Text(row.dateText)
                                .foregroundStyle(.textSecondary)
                                .accessibilityLabel(row.accessibilityLabel)

                            HStack(spacing: 6) {
                                Text(row.topSetText)
                                if row.isPR {
                                    PRBadgeView()
                                }
                            }
                            .accessibilityHidden(true)

                            Text(row.valueText)
                                .accessibilityHidden(true)
                        }
                        .foregroundStyle(.textPrimary)
                    }
                }
                .appFont(.body)
                .monospacedDigit()
            }
        }
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    ScrollView {
        ExerciseRecentSessionsCardView(
            rows: [
                ExerciseRecentSessionRow(
                    id: UUID(), dateText: "6 Dec", topSetText: "82.5 kg × 5", isPR: true, valueText: "96 kg",
                    accessibilityLabel: "6 Dec: top set 82.5 kg × 5, personal record, estimated one-rep max 96 kg"
                ),
                ExerciseRecentSessionRow(
                    id: UUID(), dateText: "29 Nov", topSetText: "80 kg × 5", isPR: false, valueText: "93 kg",
                    accessibilityLabel: "29 Nov: top set 80 kg × 5, estimated one-rep max 93 kg"
                ),
                ExerciseRecentSessionRow(
                    id: UUID(), dateText: "21 Nov 2025", topSetText: "77.5 kg × 6", isPR: false, valueText: "93 kg",
                    accessibilityLabel: "21 Nov 2025: top set 77.5 kg × 6, estimated one-rep max 93 kg"
                )
            ],
            valueTitle: "Est. 1RM"
        )
        .padding(20)
    }
    .background(Color.appBackground)
}
