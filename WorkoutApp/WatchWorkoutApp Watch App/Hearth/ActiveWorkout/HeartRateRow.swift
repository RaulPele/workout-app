//
//  HeartRateRow.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - HeartRateRow
/// The latest heart rate, or "--" until the sensor has one.
struct HeartRateRow: View {

    // MARK: - Properties
    let heartRate: Int?

    // MARK: - Body
    var body: some View {
        MetricRow(
            systemImage: "heart.fill",
            tint: .danger,
            value: heartRate?.formatted() ?? "--",
            unit: "bpm"
        )
        .accessibilityLabel("Heart rate")
        .accessibilityValue(heartRate.map { "\($0) beats per minute" } ?? "No reading yet")
    }
}
