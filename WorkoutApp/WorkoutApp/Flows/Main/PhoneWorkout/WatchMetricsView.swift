//
//  WatchMetricsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import SwiftUI

// MARK: - WatchMetricsView
/// The heart rate and calories from the Watch, large. One without a reading isn't there.
struct WatchMetricsView: View {

    // MARK: - Properties
    let heartRate: Int?
    let activeEnergy: Int?

    // MARK: - Body
    var body: some View {
        if heartRate != nil || activeEnergy != nil {
            HStack(spacing: 24) {
                if let heartRate {
                    WatchMetric(
                        value: heartRate,
                        unit: "bpm",
                        systemImage: "heart.fill",
                        color: .danger,
                        label: "Heart rate",
                        spokenUnit: "beats per minute"
                    )
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.heartRate)
                }

                if let activeEnergy {
                    WatchMetric(
                        value: activeEnergy,
                        unit: "kcal",
                        systemImage: "flame.fill",
                        color: .accent,
                        label: "Active calories",
                        spokenUnit: "kilocalories"
                    )
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.activeEnergy)
                }
            }
            // Both have to fit on the line.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }
}

// MARK: - WatchMetric
private struct WatchMetric: View {
    let value: Int
    let unit: String
    let systemImage: String
    let color: Color
    let label: String
    let spokenUnit: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: systemImage)
                .appFont(.headline)
                .foregroundStyle(color)

            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Text(value, format: .number)
                    .appFont(.stat)
                    .monospacedDigit()
                    .foregroundStyle(.textPrimary)
                Text(unit)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
        }
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(value) \(spokenUnit)")
    }
}
