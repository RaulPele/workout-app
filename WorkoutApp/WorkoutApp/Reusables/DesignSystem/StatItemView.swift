//
//  StatItemView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - StatItemView
/// One total in a stat grid: the value over its label, or a dash when it wasn't recorded.
struct StatItemView: View {

    // MARK: - Properties
    let stat: StatItem
    /// The value's text style: `.headline` in a session's stats, `.title` for Profile's totals.
    var valueStyle: AppTextStyle = .headline

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(stat.value ?? "–")
                .appFont(valueStyle)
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
