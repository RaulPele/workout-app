//
//  WorkoutControlButton.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WorkoutControlButton
/// A button on the Controls page: a large symbol on a tinted capsule, with its name below.
struct WorkoutControlButton: View {

    // MARK: - Properties
    let title: String
    let systemImage: String
    let tint: Color
    let accessibilityID: String
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        VStack(spacing: 4) {
            Button(action: action) {
                Label(title, systemImage: systemImage)
                    .labelStyle(.iconOnly)
                    .font(.title2)
                    .padding(.vertical, 6)
            }
            .tint(tint)
            .accessibilityIdentifier(accessibilityID)

            Text(title)
                .appFont(.caption)
                .foregroundStyle(.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.9)
                .accessibilityHidden(true)
        }
    }
}
