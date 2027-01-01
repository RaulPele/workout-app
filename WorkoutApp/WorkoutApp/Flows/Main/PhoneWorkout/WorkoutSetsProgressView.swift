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
    /// `nil` when nothing is planned: then it only counts, without a bar.
    let totalSetCount: Int?
    var heartRate: Int?
    var isOnWatch = false

    private var text: String {
        guard let totalSetCount else { return "\(loggedSetCount) \(loggedSetCount == 1 ? "set" : "sets")" }
        return "\(loggedSetCount) of \(totalSetCount) sets"
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                if isOnWatch {
                    HStack(spacing: 6) {
                        Image(systemName: "applewatch")
                            .foregroundStyle(.accent)
                            .accessibilityHidden(true)
                        Text("On your Apple Watch")
                            .foregroundStyle(.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.onWatch)
                }

                Text(text)
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: isOnWatch ? nil : .infinity, alignment: .leading)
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

            if let totalSetCount {
                ProgressBarView(
                    fraction: totalSetCount > 0 ? Double(loggedSetCount) / Double(totalSetCount) : 0,
                    height: 4
                )
            }
        }
        .animation(.snappy, value: loggedSetCount)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        WorkoutSetsProgressView(loggedSetCount: 1, totalSetCount: 18)
        WorkoutSetsProgressView(loggedSetCount: 9, totalSetCount: 18, heartRate: 128)
        WorkoutSetsProgressView(loggedSetCount: 6, totalSetCount: nil)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
