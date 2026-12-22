//
//  SummaryStatRow.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - SummaryStatRow
/// A total under its label. The unit is smaller than the number, so a long number keeps its size at
/// 40 mm; it shrinks only when it still doesn't fit.
struct SummaryStatRow: View {

    // MARK: - Properties
    let stat: SummaryStat

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(stat.label)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(parts.number)
                    .appFont(.stat)
                    .foregroundStyle(stat.value == nil ? Color.textSecondary : Color.textPrimary)

                if let unit = parts.unit {
                    Text(unit)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(stat.label)
        .accessibilityValue(stat.spokenValue ?? stat.value ?? "Not recorded")
        .accessibilityIdentifier(stat.accessibilityID)
    }

    // MARK: - Private Properties
    /// "6,420 kg" as "6,420" and "kg". Splits at the last space, because some languages also put
    /// spaces inside the number.
    private var parts: (number: String, unit: String?) {
        guard let value = stat.value else { return ("--", nil) }
        guard let space = value.lastIndex(where: \.isWhitespace) else { return (value, nil) }
        return (String(value[..<space]), String(value[value.index(after: space)...]))
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    ScrollView {
        ForEach(WorkoutSummary.mocked.stats) { stat in
            SummaryStatRow(stat: stat)
        }
        .scenePadding(.horizontal)
    }
}
#endif
