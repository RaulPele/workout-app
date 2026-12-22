//
//  WorkoutCompleteStreakCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WorkoutCompleteStreakCardView
/// The streak, and its heat before and after the workout: what it added is the bar's paler end.
struct WorkoutCompleteStreakCardView: View {

    // MARK: - Properties
    let streak: WorkoutCompleteStreak

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    titleText
                        .frame(maxWidth: .infinity, alignment: .leading)
                    heatText
                }

                VStack(alignment: .leading, spacing: 2) {
                    titleText
                    heatText
                }
            }

            ProgressBarView(fraction: Double(streak.heat.value) / 100, color: .accent.mix(with: .heatWhiteHot, by: 0.6))
                .overlay {
                    ProgressBarView(fraction: Double(streak.heatBefore.value) / 100, track: .clear)
                }
        }
        .cardStyle()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(streak.title)
        .accessibilityValue(streak.spokenHeat)
    }

    // MARK: - Private
    private var titleText: some View {
        Text(streak.title)
            .appFont(.title)
            .foregroundStyle(.textAccent)
    }

    private var heatText: some View {
        Text(streak.heatText)
            .appFont(.body)
            .monospacedDigit()
            .foregroundStyle(.textPrimary)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        ForEach([(1, 8, 25), (13, 66, 68), (13, 68, 68), (30, 80, 100)], id: \.1) { length, before, after in
            WorkoutCompleteStreakCardView(streak: WorkoutCompleteStreak(
                length: length,
                heatBefore: StreakHeat(value: before),
                heat: StreakHeat(value: after)
            ))
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
