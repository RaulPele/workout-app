//
//  HomeWeekStatView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeWeekStatView
/// One number on the "This week" card: the value, its label, and its change against the same
/// days last week when there's one.
struct HomeWeekStatView: View {

    // MARK: - Properties
    let stat: HomeWeekStat

    private var accessibilityValue: String {
        guard let change = stat.change else { return stat.accessibilityValue }
        return "\(stat.accessibilityValue), \(change.accessibilityLabel)"
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(stat.value)
                .appFont(.title)
                .monospacedDigit()
                .foregroundStyle(.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())

            Text(stat.label)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            if let change = stat.change {
                StatChangeView(change: change)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(stat.label)
        .accessibilityValue(accessibilityValue)
    }
}

// MARK: - Previews
#Preview {
    HStack(alignment: .top) {
        HomeWeekStatView(stat: HomeWeekStat(
            label: "Workouts",
            value: "4",
            accessibilityValue: "4",
            change: StatChange(direction: .up, text: "+1", accessibilityLabel: "1 more than the same days last week")
        ))
        HomeWeekStatView(stat: HomeWeekStat(
            label: "Time",
            value: "3h 28m",
            accessibilityValue: "3 hours, 28 minutes",
            change: StatChange(direction: .down, text: "\u{2212}19 min", accessibilityLabel: "19 minutes less than the same days last week")
        ))
        HomeWeekStatView(stat: HomeWeekStat(label: "Volume", value: "22.9 t", accessibilityValue: "22.9 tonnes", change: nil))
    }
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
