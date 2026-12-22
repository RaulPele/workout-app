//
//  AchievementsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - AchievementsView
/// Every achievement: the unlocked ones first, newest first, then the locked ones with how far
/// each one is. Pushed from the Account card.
struct AchievementsView: View {

    // MARK: - Properties
    let viewModel: AchievementsViewModel

    // MARK: - Body
    var body: some View {
        ScrollView {
            if let summary = viewModel.summary {
                VStack(alignment: .leading, spacing: 6) {
                    AchievementsHeaderView(summary: summary)

                    if !summary.unlocked.isEmpty {
                        AchievementsSectionView(title: "Unlocked", subtitle: "Newest first", items: summary.unlocked)
                    }

                    if !summary.locked.isEmpty {
                        AchievementsSectionView(title: "Locked", subtitle: "Closest first", items: summary.locked)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
        }
        .background(Color.appBackground)
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews
private struct AchievementsPreview: View {
    let weeks: Int

    var body: some View {
        // Tuesday 22 December 2026.
        let now = Date(timeIntervalSince1970: 1_797_951_600)
        NavigationStack {
            AchievementsView(
                viewModel: AchievementsViewModel(
                    statsService: MockedWorkoutStatsService(
                        sessions: SampleHistory(weeks: weeks, now: now).sessions,
                        now: now
                    )
                )
            )
        }
    }
}

#Preview("Half a year") {
    AchievementsPreview(weeks: 26)
}

#Preview("Two weeks") {
    AchievementsPreview(weeks: 2)
}

#Preview("Nothing unlocked") {
    AchievementsPreview(weeks: 0)
}

#Preview("Everything unlocked") {
    AchievementsPreview(weeks: 52)
}

#Preview("Large text") {
    AchievementsPreview(weeks: 5)
        .dynamicTypeSize(.accessibility3)
}
