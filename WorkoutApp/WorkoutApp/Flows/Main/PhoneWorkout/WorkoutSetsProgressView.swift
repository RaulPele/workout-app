//
//  WorkoutSetsProgressView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutSetsProgressView
/// "1 of 18 sets" over a thin bar, with the heart rate when there is one.
struct WorkoutSetsProgressView: View {

    // MARK: - Properties
    let loggedSetCount: Int
    let totalSetCount: Int
    var heartRate: Int?

    private var fraction: Double {
        totalSetCount > 0 ? Double(loggedSetCount) / Double(totalSetCount) : 0
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("\(loggedSetCount) of \(totalSetCount) sets")
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.setsBar)

                if let heartRate {
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.danger)
                        Text("\(heartRate) bpm")
                            .monospacedDigit()
                            .foregroundStyle(.textPrimary)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Heart rate")
                    .accessibilityValue("\(heartRate) beats per minute")
                }
            }
            .appFont(.caption)
            .lineLimit(1)
            // Both have to fit on the line.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)

            ProgressBarView(fraction: fraction, height: 4)
        }
        .animation(.snappy, value: loggedSetCount)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        WorkoutSetsProgressView(loggedSetCount: 1, totalSetCount: 18)
        WorkoutSetsProgressView(loggedSetCount: 9, totalSetCount: 18, heartRate: 128)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
