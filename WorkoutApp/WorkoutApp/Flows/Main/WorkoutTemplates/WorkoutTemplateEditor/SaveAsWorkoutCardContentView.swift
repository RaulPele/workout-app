//
//  SaveAsWorkoutCardContentView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SaveAsWorkoutCardContentView
/// An icon in a circle next to two lines of text, or above them at accessibility text sizes.
struct SaveAsWorkoutCardContentView: View {

    // MARK: - Properties
    let title: String
    let message: String
    let systemImage: String
    let tint: Color

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .headline) private var iconSize: CGFloat = 44

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            Image(systemName: systemImage)
                .appFont(.title2)
                .foregroundStyle(tint)
                .frame(width: min(iconSize, 66), height: min(iconSize, 66))
                .background(Color.surfaceRaised, in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text(message)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
