//
//  SetStackRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - SetStackRowView
/// One set at accessibility text sizes: "Set 2" over "82.5 kg × 5" with its PR badge, over
/// "Est. 1RM 96 kg" when it has one.
struct SetStackRowView: View {

    // MARK: - Properties
    let row: SessionSetRow

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Set \(row.number)")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            HStack(spacing: 6) {
                Text(row.setText)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                if row.isPR {
                    PRBadgeView()
                }
            }

            if row.hasOneRepMax {
                Text("Est. 1RM \(row.oneRepMaxText)")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.accessibilityLabel)
    }
}
