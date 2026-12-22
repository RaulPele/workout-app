//
//  AchievementsHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - AchievementsHeaderView
/// The top of the list: "7 of 12 unlocked" over a bar with a segment for each achievement.
struct AchievementsHeaderView: View {

    // MARK: - Properties
    let summary: AchievementsSummary

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(summary.countText)
                .appFont(.largeTitle)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 4) {
                ForEach(0..<summary.totalCount, id: \.self) { index in
                    Capsule()
                        .fill(index < summary.unlocked.count ? Color.accent : Color.track)
                        .frame(height: 8)
                }
            }
            .accessibilityHidden(true)

            if summary.unlocked.isEmpty {
                Text("Every workout with a logged set counts.")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 40) {
        AchievementsHeaderView(summary: .preview(weeks: 26))
        AchievementsHeaderView(summary: .preview(weeks: 0))
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
