//
//  RestTimeRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - RestTimeRowView
/// The button that changes the rest time, for large text, which has no room for it inside the countdown's ring.
struct RestTimeRowView: View {

    // MARK: - Properties
    let duration: TimeInterval
    let onTap: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Rest time")
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)

                    Text(duration.restFormatted)
                        .appFont(.stat)
                        .foregroundStyle(.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.down")
                    .appFont(.headline)
                    .foregroundStyle(.textAccent)
            }
            .cardStyle()
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rest time")
        .accessibilityValue(duration.spokenDuration)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.changeRestTime)
    }
}

// MARK: - Previews
#Preview {
    RestTimeRowView(duration: 90) {}
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
