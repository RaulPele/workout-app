//
//  ProgressInsightRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ProgressInsightRowView
/// The insight card's content: the dragon, a line of text and a caption, and a chevron when it
/// opens something.
struct ProgressInsightRowView: View {

    // MARK: - Properties
    let title: String
    let subtitle: String
    let dragon: Dragon?
    var reaction: DragonReaction?
    var showsChevron = false

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            if let dragon {
                DragonView(dragon: dragon, size: 80, reaction: reaction, hasHaptics: false)
                    .accessibilityHidden(true)
            }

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
        .cardStyle(padding: EdgeInsets(top: 10, leading: 8, bottom: 10, trailing: 16))
    }
}

// MARK: - Previews
#Preview {
    let dragon = Dragon(stage: .hatchling, heat: StreakHeat(value: 66))
    VStack(spacing: 14) {
        ProgressInsightRowView(
            title: "Barbell Squat is up 9 kg in 8 weeks.",
            subtitle: "Your fastest-improving lift",
            dragon: dragon,
            showsChevron: true
        )
        ProgressInsightRowView(
            title: "No lift is trending up yet",
            subtitle: "Your fastest-improving lift shows here once a lift with 3 sessions in this range gets stronger.",
            dragon: dragon
        )
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
