//
//  FeatureRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - FeatureRowView
/// One line of what the app does, for an intro screen: an accent icon in a small round badge,
/// then the text.
struct FeatureRowView: View {

    // MARK: - Properties
    let title: String
    let systemImage: String

    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 40

    // MARK: - Body
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .appFont(.headline)
                .foregroundStyle(.accent)
                .frame(width: badgeSize, height: badgeSize)
                .background(Color.surface, in: .circle)
                .overlay {
                    Circle().strokeBorder(Color.border, lineWidth: 1)
                }
                .accessibilityHidden(true)

            Text(title)
                .appFont(.body)
                .fontWeight(.medium)
                .foregroundStyle(.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(alignment: .leading, spacing: 14) {
        FeatureRowView(title: "Build your own workouts", systemImage: "dumbbell")
        FeatureRowView(title: "Train from your iPhone or Apple Watch", systemImage: "applewatch")
    }
    .padding(32)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
