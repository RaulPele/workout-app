//
//  ProgressInsightRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ProgressInsightRowView
/// The insight card's content: an accent icon where the dragon will go (phase 5), a line of
/// text and a caption, and a chevron when it opens something.
struct ProgressInsightRowView: View {

    // MARK: - Properties
    let title: String
    let subtitle: String
    let systemImage: String
    /// The dimmer look for the neutral line, when no lift stands out.
    var isMuted = false
    var showsChevron = false

    @ScaledMetric(relativeTo: .title) private var iconSize: CGFloat = 52

    // MARK: - Body
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(isMuted ? Color.textSecondary : Color.accent)
                .frame(width: min(iconSize, 88), height: min(iconSize, 88))
                .background(isMuted ? Color.surfaceRaised : Color.accent.opacity(0.14), in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .appFont(.body)
                    .fontWeight(.semibold)
                    .foregroundStyle(.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(subtitle)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundStyle(.textSecondary)
                    .accessibilityHidden(true)
            }
        }
        .cardStyle(padding: EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 16))
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        ProgressInsightRowView(
            title: "Barbell Squat is up 9 kg in 8 weeks.",
            subtitle: "Your fastest-improving lift",
            systemImage: "chart.line.uptrend.xyaxis",
            showsChevron: true
        )
        ProgressInsightRowView(
            title: "No lift is trending up yet",
            subtitle: "Your fastest-improving lift shows here once a lift with 3 sessions in this range gets stronger.",
            systemImage: "chart.line.flattrend.xyaxis",
            isMuted: true
        )
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
