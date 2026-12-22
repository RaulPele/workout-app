//
//  AchievementBadgeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - AchievementBadgeView
/// An achievement's symbol in a circle: an accent ring once it's unlocked, a small lock and muted
/// colours before. Decorative: the text next to it says the same.
struct AchievementBadgeView: View {

    // MARK: - Size
    enum Size {
        /// In a list row.
        case row
        /// On the Account card.
        case card

        var diameter: CGFloat {
            switch self {
            case .row: 44
            case .card: 56
            }
        }

        var ringWidth: CGFloat {
            switch self {
            case .row: 2
            case .card: 3
            }
        }
    }

    // MARK: - Properties
    let achievement: Achievement
    let isUnlocked: Bool
    let size: Size

    /// Grows with the text, up to one and a half times.
    @ScaledMetric(relativeTo: .headline) private var textScale: CGFloat = 1

    private var scale: CGFloat {
        min(textScale, 1.5)
    }

    // MARK: - Body
    var body: some View {
        let diameter = size.diameter * scale

        Image(systemName: achievement.systemImage)
            .resizable()
            .scaledToFit()
            .frame(width: diameter * 0.42, height: diameter * 0.42)
            .foregroundStyle(isUnlocked ? Color.textPrimary : Color.textSecondary)
            .frame(width: diameter, height: diameter)
            .background(Color.surfaceRaised, in: .circle)
            .overlay {
                Circle().strokeBorder(
                    isUnlocked ? Color.accent : Color.border,
                    lineWidth: isUnlocked ? size.ringWidth : 1
                )
            }
            .overlay(alignment: .bottomTrailing) {
                if !isUnlocked {
                    AchievementLockView(diameter: 20 * scale)
                        .offset(x: 3, y: 3)
                }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - AchievementLockView
/// The lock on a locked badge's edge, cut out of it by a ring in the card's colour.
private struct AchievementLockView: View {
    let diameter: CGFloat

    var body: some View {
        Image(systemName: "lock.fill")
            .resizable()
            .scaledToFit()
            .frame(width: diameter * 0.45, height: diameter * 0.45)
            .foregroundStyle(.textPrimary)
            .frame(width: diameter, height: diameter)
            .background(Color.border, in: .circle)
            .overlay {
                Circle().strokeBorder(Color.surface, lineWidth: 2)
            }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 20) {
        ForEach([true, false], id: \.self) { isUnlocked in
            LazyVGrid(columns: Array(repeating: GridItem(), count: 6), spacing: 12) {
                ForEach(Achievement.allCases) { achievement in
                    AchievementBadgeView(achievement: achievement, isUnlocked: isUnlocked, size: .row)
                }
            }
        }
        HStack(spacing: 20) {
            AchievementBadgeView(achievement: .slowBurn, isUnlocked: true, size: .card)
            AchievementBadgeView(achievement: .slowBurn, isUnlocked: false, size: .card)
        }
    }
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
