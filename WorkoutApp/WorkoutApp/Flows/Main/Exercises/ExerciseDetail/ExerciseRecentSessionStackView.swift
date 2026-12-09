//
//  ExerciseRecentSessionStackView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseRecentSessionStackView
/// One recent session as a short stack, for accessibility text sizes where three columns don't
/// fit: the date, the top set with its PR badge, then the est. 1RM.
struct ExerciseRecentSessionStackView: View {

    // MARK: - Properties
    let row: ExerciseRecentSessionRow
    let valueTitle: String

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(row.dateText)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            HStack(spacing: 6) {
                Text(row.topSetText)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                if row.isPR {
                    PRBadgeView()
                }
            }

            Text("\(valueTitle) \(row.valueText)")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.accessibilityLabel)
    }
}
