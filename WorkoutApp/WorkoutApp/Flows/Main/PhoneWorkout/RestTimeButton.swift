//
//  RestTimeButton.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - RestTimeButton
/// The rest time as a small button that changes it: "of 1:30" under the countdown, "Rest 1:30" beside it.
struct RestTimeButton: View {

    // MARK: - Properties
    let title: String
    let duration: TimeInterval
    let onTap: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Text(title)
                    .monospacedDigit()
                Image(systemName: "chevron.down")
                    .imageScale(.small)
            }
        }
        .buttonStyle(WorkoutCapsuleButtonStyle(foregroundColor: .textAccent))
        .accessibilityLabel("Rest time")
        .accessibilityValue(duration.spokenDuration)
        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.changeRestTime)
    }
}

// MARK: - Previews
#Preview {
    RestTimeButton(title: "of 1:30", duration: 90) {}
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
}
