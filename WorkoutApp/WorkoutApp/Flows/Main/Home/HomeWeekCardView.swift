//
//  HomeWeekCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeWeekCardView
/// "This week": workouts, time and volume so far with their changes against the same days last
/// week, over a bar per day. With nothing yet this week it keeps its zeros and empty days, and says so.
struct HomeWeekCardView: View {

    // MARK: - Properties
    let summary: HomeWeekSummary

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeaderView(title: "This week", subtitle: summary.hasChanges ? "Change vs last week" : nil)

            HomeWeekStatsView(stats: summary.stats)

            HomeWeekBarsView(days: summary.days, accessibilityLabel: summary.daysAccessibilityLabel)

            if !summary.hasWorkouts {
                Label("No workouts yet this week.", systemImage: "calendar")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .transition(.opacity)
            }
        }
        .animation(.snappy, value: summary.hasWorkouts)
        .cardStyle()
    }
}

// MARK: - Previews
#Preview("This week") {
    let stats = WorkoutStats(sessions: SampleHistory.preview.sessions)
    HomeWeekCardView(summary: HomeWeekSummary(comparison: stats.weekComparison(), now: stats.now, calendar: stats.calendar))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("Nothing this week") {
    let lastWeek = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: .now) ?? .now
    let stats = WorkoutStats(sessions: SampleHistory(weeks: 4, now: lastWeek).sessions)
    HomeWeekCardView(summary: HomeWeekSummary(comparison: stats.weekComparison(), now: stats.now, calendar: stats.calendar))
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
