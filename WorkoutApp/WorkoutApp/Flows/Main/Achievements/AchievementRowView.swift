//
//  AchievementRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - AchievementRowView
/// One achievement in the list: its badge, name and what it takes, then the date it was unlocked,
/// or a bar with how far it is. VoiceOver reads the whole row as one.
struct AchievementRowView: View {

    // MARK: - Properties
    let item: AchievementItem

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: item.isUnlocked ? .center : .top, spacing: 14))

        layout {
            AchievementBadgeView(achievement: item.achievement, isUnlocked: item.isUnlocked, size: .row)

            VStack(alignment: .leading, spacing: 1) {
                Text(item.achievement.title)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text(item.achievement.requirement)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)

                if !item.isUnlocked {
                    AchievementProgressView(item: item)
                        .padding(.top, 7)
                } else if let rewardText = item.rewardText {
                    Text(rewardText)
                        .appFont(.caption)
                        .foregroundStyle(.textAccent)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)

            if item.isUnlocked {
                Text(item.statusText)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color.surface)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.accessibilityLabel)
        .accessibilityValue(item.accessibilityValue)
    }
}

// MARK: - AchievementProgressView
/// A locked achievement's bar, with "7 of 10" and what it unlocks under it: side by side when they
/// fit, one above the other when they don't.
private struct AchievementProgressView: View {
    let item: AchievementItem

    @ScaledMetric(relativeTo: .caption) private var barHeight: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Capsule()
                .fill(Color.track)
                .overlay {
                    AchievementBarFill(fraction: item.fraction)
                        .fill(Color.accent)
                }
                .frame(height: min(barHeight, 12))

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    statusText
                        .frame(maxWidth: .infinity, alignment: .leading)
                    rewardText
                }

                VStack(alignment: .leading, spacing: 2) {
                    statusText
                    rewardText
                }
            }
            .appFont(.caption)
        }
    }

    // MARK: - Private
    private var statusText: some View {
        Text(item.statusText)
            .monospacedDigit()
            .foregroundStyle(.textSecondary)
    }

    @ViewBuilder
    private var rewardText: some View {
        if let rewardText = item.rewardText {
            Text(rewardText)
                .foregroundStyle(.textAccent)
        }
    }
}

// MARK: - AchievementBarFill
/// The filled part of the bar. Nothing at zero, and never shorter than it's high above that.
private struct AchievementBarFill: Shape {
    var fraction: Double

    func path(in rect: CGRect) -> Path {
        guard fraction > 0 else { return Path() }
        let width = max(rect.height, rect.width * fraction)
        return Capsule().path(in: CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height))
    }
}

// MARK: - Previews
#Preview {
    let summary = AchievementsSummary.preview(weeks: 5)
    ScrollView {
        VStack(spacing: 14) {
            RowsCardView(items: summary.unlocked) { AchievementRowView(item: $0) }
            RowsCardView(items: summary.locked) { AchievementRowView(item: $0) }
        }
        .padding(20)
    }
    .background(Color.appBackground)
}
