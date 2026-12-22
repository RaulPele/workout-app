//
//  AchievementsSectionView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - AchievementsSectionView
/// "Unlocked" or "Locked" with its achievements in one card.
struct AchievementsSectionView: View {

    // MARK: - Properties
    let title: String
    let subtitle: String
    let items: [AchievementItem]

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: title, subtitle: subtitle)

            RowsCardView(items: items) { item in
                AchievementRowView(item: item)
            }
        }
    }
}

// MARK: - Previews
#Preview {
    ScrollView {
        AchievementsSectionView(
            title: "Unlocked",
            subtitle: "Newest first",
            items: AchievementsSummary.preview(weeks: 12).unlocked
        )
        .padding(20)
    }
    .background(Color.appBackground)
}
