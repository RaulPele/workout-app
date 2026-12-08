//
//  SessionStatView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - SessionStatView
/// One total in the stats card: the value over its label, or a dash when it wasn't recorded.
struct SessionStatView: View {

    // MARK: - Properties
    let stat: SessionStat

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(stat.value ?? "–")
                .appFont(.headline)
                .monospacedDigit()
                .foregroundStyle(stat.value == nil ? Color.textSecondary : Color.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(stat.label)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(stat.label)
        .accessibilityValue(stat.value ?? "Not recorded")
    }
}
