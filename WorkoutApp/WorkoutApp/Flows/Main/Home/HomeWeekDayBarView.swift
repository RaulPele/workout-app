//
//  HomeWeekDayBarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeWeekDayBarView
/// One day on the "This week" card: an accent bar for the volume lifted, on a baseline, over the
/// day's initial. Today's initial is highlighted.
struct HomeWeekDayBarView: View {

    // MARK: - Properties
    let day: HomeWeekDay
    /// The tallest bar's height.
    let plotHeight: CGFloat

    private let barWidth: CGFloat = 20
    /// So a light day, or a bodyweight-only one, still shows.
    private let minimumBarHeight: CGFloat = 4

    private var barHeight: CGFloat {
        guard day.hasBar else { return 0 }
        return max(minimumBarHeight, plotHeight * day.fraction)
    }

    // MARK: - Body
    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottom) {
                Rectangle()
                    .fill(Color.chartGrid)
                    .frame(height: 1)

                UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4, style: .continuous)
                    .fill(Color.accent)
                    .frame(width: barWidth, height: barHeight)
                    .opacity(day.hasBar ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: plotHeight, maxHeight: plotHeight, alignment: .bottom)

            Text(day.label)
                .appFont(.caption)
                .fontWeight(day.isToday ? .semibold : .medium)
                .foregroundStyle(day.isToday ? Color.textPrimary : Color.textSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.isToday ? "Today, \(day.name)" : day.name)
        .accessibilityValue(day.accessibilityValue)
    }
}
