//
//  ExerciseProgressChartCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseProgressChartCardView
/// The chart card: its title and window ("Estimated 1RM, kg · Last 12 weeks") over the chart, or
/// over a message when the window has nothing to draw.
struct ExerciseProgressChartCardView: View {

    // MARK: - Properties
    let chart: ExerciseProgressChart
    let subtitle: String
    /// Shown in the chart's place, e.g. "Not done in the last 12 weeks. Last done 3 Aug 2026."
    let message: String?

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CardHeaderView(title: chart.title, subtitle: subtitle)

            if let message {
                Text(message)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                ExerciseProgressChartView(chart: chart)
            }
        }
        .cardStyle()
    }
}
