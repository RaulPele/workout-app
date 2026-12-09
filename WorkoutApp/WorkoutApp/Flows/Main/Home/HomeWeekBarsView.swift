//
//  HomeWeekBarsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeWeekBarsView
/// A bar per day of this week for the volume lifted, first weekday to last, scaled to the heaviest
/// day. Plain shapes rather than Swift Charts: seven bars with no axis need no scale or ticks.
struct HomeWeekBarsView: View {

    // MARK: - Properties
    let days: [HomeWeekDay]
    /// e.g. "Volume per day this week. Trained Monday and Thursday."
    let accessibilityLabel: String

    @ScaledMetric(relativeTo: .footnote) private var plotHeight: CGFloat = 56

    // MARK: - Body
    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(days) { day in
                HomeWeekDayBarView(day: day, plotHeight: min(plotHeight, 112))
            }
        }
        .animation(.snappy, value: days)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }
}

// MARK: - Previews
#Preview {
    let stats = WorkoutStats(sessions: SampleHistory.preview.sessions)
    HomeWeekBarsView(
        days: HomeWeekSummary(comparison: stats.weekComparison(), now: stats.now, calendar: stats.calendar).days,
        accessibilityLabel: "Volume per day this week"
    )
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
