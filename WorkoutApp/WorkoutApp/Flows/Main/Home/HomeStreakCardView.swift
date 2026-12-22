//
//  HomeStreakCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - HomeStreakCardView
/// The streak card above "This week": the dragon, the streak and what keeps it lit, and how hot
/// his heart burns. Opens his own screen. At accessibility text sizes he goes above the text.
struct HomeStreakCardView: View {

    // MARK: - Properties
    let summary: HomeStreakSummary
    let dragon: Dragon
    let onOpen: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 10))

        Button(action: onOpen) {
            layout {
                DragonView(dragon: dragon, size: 118)
                    .background {
                        DragonGlowView(heat: dragon.heat, opacity: 0.22)
                            .frame(width: 200, height: 180)
                    }

                VStack(alignment: .leading, spacing: 6) {
                    Text(summary.title)
                        .appFont(.stat)
                        .foregroundStyle(summary.isLit ? Color.accent : Color.textPrimary)
                        .contentTransition(.numericText())

                    Text(summary.message)
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)

                    ProgressBarView(fraction: Double(summary.heat.value) / 100, color: summary.heat.color)
                        .animation(.snappy, value: summary.heat)
                        .padding(.top, 2)

                    HeatCaptionView(heatText: summary.heatText)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .cardStyle(
                padding: EdgeInsets(
                    top: 12,
                    leading: dynamicTypeSize.isAccessibilitySize ? 16 : 8,
                    bottom: 12,
                    trailing: 16
                )
            )
            // His glow is larger than his place on the card.
            .clipShape(.rect(cornerRadius: CardStyle.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(summary.accessibilityLabel) \(dragon.accessibilityLabel).")
        .accessibilityValue(summary.accessibilityValue)
        .accessibilityHint("Opens your dragon")
        .accessibilityAddTraits(.isButton)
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

// MARK: - Previews
/// The card on Tuesday 22 December 2026, for a streak of `length` days whose latest workout was
/// `daysAgo` days before.
private struct HomeStreakCardPreview: View {
    var stats: WorkoutStats

    init(length: Int, lastWorkoutDaysAgo daysAgo: Int) {
        let now = Date(timeIntervalSince1970: 1_797_951_600)
        stats = WorkoutStats(
            sessions: SampleHistory.streakSessions(
                from: SampleHistory.templates(),
                length: length,
                lastWorkoutDaysAgo: daysAgo,
                now: now
            ),
            now: now
        )
    }

    init(stats: WorkoutStats) {
        self.stats = stats
    }

    var body: some View {
        HomeStreakCardView(
            summary: HomeStreakSummary(
                streak: stats.trainingStreak(),
                heat: stats.streakHeat(),
                calendar: stats.calendar
            ),
            dragon: Dragon(stats: stats, state: DragonState()),
            onOpen: {}
        )
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
    }
}

#Preview("Trained today") {
    HomeStreakCardPreview(length: 12, lastWorkoutDaysAgo: 0)
}

#Preview("Rest day") {
    HomeStreakCardPreview(length: 12, lastWorkoutDaysAgo: 2)
}

#Preview("Last day") {
    HomeStreakCardPreview(length: 12, lastWorkoutDaysAgo: 4)
}

#Preview("Blue") {
    HomeStreakCardPreview(length: 30, lastWorkoutDaysAgo: 1)
}

#Preview("First day") {
    HomeStreakCardPreview(length: 1, lastWorkoutDaysAgo: 0)
}

#Preview("Ended") {
    HomeStreakCardPreview(length: 12, lastWorkoutDaysAgo: 5)
}

#Preview("No logged sets yet") {
    HomeStreakCardPreview(stats: .empty)
}
