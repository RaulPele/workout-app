//
//  MetricRow.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - MetricRow
/// A live number with its symbol and unit, such as "128 bpm".
struct MetricRow: View {

    // MARK: - Properties
    let systemImage: String
    let tint: Color
    let value: String
    let unit: String

    @ScaledMetric(relativeTo: .body) private var iconWidth = 20

    // MARK: - Body
    var body: some View {
        HStack {
            Image(systemName: systemImage)
                .font(.body)
                .foregroundStyle(tint)
                .frame(width: iconWidth)
                .accessibilityHidden(true)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .appFont(.stat)
                    .foregroundStyle(.textPrimary)

                Text(unit)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .lineLimit(1)
        }
        .accessibilityElement(children: .ignore)
    }
}
