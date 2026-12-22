//
//  WorkoutCompleteNewsCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WorkoutCompleteNewsCardView
/// A card for one piece of news: a picture, a small label such as "New best", and what it is.
struct WorkoutCompleteNewsCardView<Picture: View, Content: View>: View {

    // MARK: - Properties
    let label: String
    @ViewBuilder let picture: Picture
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 14))

        layout {
            picture
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .appFont(.caption)
                    .fontWeight(.semibold)
                    .textCase(.uppercase)
                    .tracking(0.7)
                    .foregroundStyle(.textSecondary)

                content
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle(padding: CardStyle.rowPadding)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - WorkoutCompleteAchievementCardView
/// An achievement the workout unlocked.
struct WorkoutCompleteAchievementCardView: View {

    // MARK: - Properties
    let item: AchievementItem

    // MARK: - Body
    var body: some View {
        WorkoutCompleteNewsCardView(label: "New achievement") {
            AchievementBadgeView(achievement: item.achievement, isUnlocked: true, size: .row)
        } content: {
            Text(item.achievement.title)
                .appFont(.headline)
                .foregroundStyle(.textPrimary)

            Text(item.achievement.requirement)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            if let rewardText = item.rewardText {
                Text(rewardText)
                    .appFont(.caption)
                    .foregroundStyle(.textAccent)
            }
        }
    }
}

// MARK: - WorkoutCompleteNewBestCardView
/// The PRs of the workout, the biggest gain first.
struct WorkoutCompleteNewBestCardView: View {

    // MARK: - Properties
    let newBests: [NewBest]

    @ScaledMetric(relativeTo: .headline) private var iconSize: CGFloat = 44

    private static let maxShown = 3

    // MARK: - Body
    var body: some View {
        let hiddenCount = newBests.count - Self.maxShown

        WorkoutCompleteNewsCardView(label: newBests.count == 1 ? "New best" : "New bests") {
            Image(systemName: "trophy.fill")
                .appFont(.title2)
                .foregroundStyle(.textAccent)
                .frame(width: min(iconSize, 66), height: min(iconSize, 66))
                .background(Color.surfaceRaised, in: .circle)
        } content: {
            ForEach(newBests.prefix(Self.maxShown)) { newBest in
                Text(Self.text(for: newBest))
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
            }

            if hiddenCount > 0 {
                Text("And \(hiddenCount) more")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
    }

    // MARK: - Private Methods
    /// "Bench Press · 82.5 kg × 5", with the set kept on one line.
    private static func text(for newBest: NewBest) -> String {
        let set = "\(newBest.performedSet.weight.kilogramsFormatted) × \(newBest.performedSet.reps)"
        return "\(newBest.definition.name) · \(set.replacing(" ", with: "\u{00A0}"))"
    }
}
