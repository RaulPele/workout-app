//
//  AchievementsCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - AchievementsCardView
/// Account's "Achievements" card: how many are unlocked, four badges and a link to all of them.
/// Until the sessions have loaded it shows blank badges and no count.
struct AchievementsCardView: View {

    // MARK: - Properties
    let viewModel: AchievementsViewModel

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 6, alignment: .top), count: dynamicTypeSize.isAccessibilitySize ? 2 : 4)
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeaderView(title: "Achievements", subtitle: viewModel.summary?.countText)

            LazyVGrid(columns: columns, spacing: 14) {
                if let summary = viewModel.summary {
                    ForEach(summary.highlights) { item in
                        AchievementHighlightView(item: item)
                    }
                } else {
                    ForEach(0..<4, id: \.self) { _ in
                        AchievementPlaceholderView()
                    }
                }
            }

            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.border)
                    .frame(height: 1)
                    .accessibilityHidden(true)

                NavigationLink {
                    AchievementsView(viewModel: viewModel)
                } label: {
                    HStack(spacing: 8) {
                        Text("See all achievements")
                            .appFont(.body)
                            .fontWeight(.medium)
                            .foregroundStyle(.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Image(systemName: "chevron.right")
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 8)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .cardStyle(padding: EdgeInsets(top: 16, leading: 16, bottom: 6, trailing: 16))
    }
}

// MARK: - AchievementHighlightView
/// A badge with its name under it.
private struct AchievementHighlightView: View {
    let item: AchievementItem

    var body: some View {
        VStack(spacing: 8) {
            AchievementBadgeView(achievement: item.achievement, isUnlocked: item.isUnlocked, size: .card)

            Text(item.achievement.title)
                .appFont(.caption)
                .fontWeight(.medium)
                .foregroundStyle(item.isUnlocked ? Color.textPrimary : Color.textSecondary)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.achievement.title)
        .accessibilityValue(item.isUnlocked ? item.spokenStatus : "Locked. \(item.spokenStatus)")
    }
}

// MARK: - AchievementPlaceholderView
/// Holds a badge's place while the sessions load.
private struct AchievementPlaceholderView: View {
    @ScaledMetric(relativeTo: .headline) private var textScale: CGFloat = 1

    var body: some View {
        let diameter = AchievementBadgeView.Size.card.diameter * min(textScale, 1.5)

        VStack(spacing: 8) {
            Circle()
                .fill(Color.track)
                .frame(width: diameter, height: diameter)

            Text(verbatim: " ")
                .appFont(.caption)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Previews
private struct AchievementsCardPreview: View {
    /// `nil` for a card that's still loading.
    let weeks: Int?

    var body: some View {
        // Tuesday 22 December 2026.
        let now = Date(timeIntervalSince1970: 1_797_951_600)
        let statsService: any WorkoutStatsServiceProtocol = if let weeks {
            MockedWorkoutStatsService(sessions: SampleHistory(weeks: weeks, now: now).sessions, now: now)
        } else {
            // Never loaded, so it never publishes.
            WorkoutStatsService(workoutRepository: MockedWorkoutSessionRepository())
        }

        NavigationStack {
            AchievementsCardView(viewModel: AchievementsViewModel(statsService: statsService))
                .padding(20)
                .frame(maxHeight: .infinity)
                .background(Color.appBackground)
        }
    }
}

#Preview("Four latest") {
    AchievementsCardPreview(weeks: 26)
}

#Preview("Fewer than four") {
    AchievementsCardPreview(weeks: 1)
}

#Preview("Nothing unlocked") {
    AchievementsCardPreview(weeks: 0)
}

#Preview("Loading") {
    AchievementsCardPreview(weeks: nil)
}

#Preview("Large text") {
    AchievementsCardPreview(weeks: 26)
        .dynamicTypeSize(.accessibility3)
}
