//
//  ProgressVolumeCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ProgressVolumeCardView
/// "Weekly volume" or "Monthly volume": the current week's or month's volume so far and its
/// change, over a bar per week or month. At accessibility text sizes the change goes under the
/// value.
struct ProgressVolumeCardView: View {

    // MARK: - Properties
    let chart: ProgressVolumeChart
    /// e.g. "Last 8 weeks".
    let subtitle: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let valueLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))

        VStack(alignment: .leading, spacing: 10) {
            CardHeaderView(title: chart.title, subtitle: subtitle)

            valueLayout {
                Text(chart.currentValueText)
                    .appFont(.stat)
                    .foregroundStyle(.textPrimary)
                    .contentTransition(.numericText())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(chart.currentAccessibilityLabel)

                if let change = chart.change {
                    VolumeChangeView(change: change)
                }
            }

            // A chart per range: switching ranges crossfades rather than morphing the bars from
            // weeks into months.
            ProgressVolumeChartView(chart: chart)
                .id(chart.range)
        }
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    let stats = WorkoutStats(sessions: SampleHistory(weeks: 52).sessions)
    ScrollView {
        VStack(spacing: 14) {
            ProgressVolumeCardView(chart: ProgressVolumeChart(stats: stats, range: .eightWeeks), subtitle: "Last 8 weeks")
            ProgressVolumeCardView(chart: ProgressVolumeChart(stats: stats, range: .oneYear), subtitle: "Last 12 months")
        }
        .padding(20)
    }
    .background(Color.appBackground)
}
