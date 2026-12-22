//
//  HomeStreakCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - HomeStreakCardView
/// The streak card above "This week": a flame, the streak and what keeps it lit, and how hot it
/// burns. At accessibility text sizes the flame goes above the text.
struct HomeStreakCardView: View {

    // MARK: - Properties
    let summary: HomeStreakSummary

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            HomeStreakFlameView(isLit: summary.isLit)

            VStack(alignment: .leading, spacing: 6) {
                Text(summary.title)
                    .appFont(.stat)
                    .foregroundStyle(summary.isLit ? Color.accent : Color.textPrimary)
                    .contentTransition(.numericText())

                Text(summary.message)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)

                HeatBarView(heat: summary.heat)
                    .padding(.top, 2)

                HeatCaptionView(heatText: summary.heatText)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle()
        // The flame's glow is larger than its place on the card.
        .clipShape(.rect(cornerRadius: CardStyle.cornerRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary.accessibilityLabel)
        .accessibilityValue(summary.accessibilityValue)
    }
}

// MARK: - HeatCaptionView
/// "Heart heat" and "Gold · 66" under the bar, on two lines when they don't fit on one.
private struct HeatCaptionView: View {
    let heatText: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                Text("Heart heat")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(heatText)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Heart heat")
                Text(heatText)
            }
        }
        .appFont(.caption)
        .fontWeight(.medium)
        .monospacedDigit()
        .foregroundStyle(.textSecondary)
    }
}

// MARK: - Preview Data
extension HomeStreakSummary {

    /// The card on Tuesday 22 December 2026, for a streak of `length` days whose latest workout
    /// was `daysAgo` days before.
    static func preview(length: Int, lastWorkoutDaysAgo daysAgo: Int) -> HomeStreakSummary {
        let now = Date(timeIntervalSince1970: 1_797_951_600)
        let stats = WorkoutStats(
            sessions: SampleHistory.streakSessions(
                from: SampleHistory.templates(),
                length: length,
                lastWorkoutDaysAgo: daysAgo,
                now: now
            ),
            now: now
        )
        return HomeStreakSummary(streak: stats.trainingStreak(), heat: stats.streakHeat(), calendar: stats.calendar)
    }
}

// MARK: - Previews
#Preview("Trained today") {
    HomeStreakCardView(summary: .preview(length: 12, lastWorkoutDaysAgo: 0))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("Rest day") {
    HomeStreakCardView(summary: .preview(length: 12, lastWorkoutDaysAgo: 2))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("Last day") {
    HomeStreakCardView(summary: .preview(length: 12, lastWorkoutDaysAgo: 4))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("Blue") {
    HomeStreakCardView(summary: .preview(length: 30, lastWorkoutDaysAgo: 1))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("First day") {
    HomeStreakCardView(summary: .preview(length: 1, lastWorkoutDaysAgo: 0))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("Ended") {
    HomeStreakCardView(summary: .preview(length: 12, lastWorkoutDaysAgo: 5))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("No logged sets yet") {
    let stats = WorkoutStats.empty
    HomeStreakCardView(summary: HomeStreakSummary(
        streak: stats.trainingStreak(),
        heat: stats.streakHeat(),
        calendar: stats.calendar
    ))
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
