//
//  ProgressVolumeChartView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Charts
import SwiftUI

// MARK: - ProgressVolumeChartView
/// A bar per week or month, the current one in accent with its value on top and the earlier ones
/// muted, over gridlines in tonnes. Every bar or every other one is labelled, always including the
/// current one ("This wk"), and fewer at accessibility text sizes. At those sizes the current bar
/// drops its value: it'd run over the next bar, and the card shows it large just above.
struct ProgressVolumeChartView: View {

    // MARK: - Properties
    let chart: ProgressVolumeChart

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .footnote) private var height: CGFloat = 150
    /// The top tick's label is centred on the top gridline, so half of it sticks up out of the
    /// chart's frame. This keeps it clear of the value above at every text size.
    @ScaledMetric(relativeTo: .caption) private var topLabelOverhang: CGFloat = 8
    /// The last bar's label is centred under it and wider than the bar; this keeps it in.
    @ScaledMetric(relativeTo: .caption) private var trailingInset: CGFloat = 8

    /// At accessibility sizes the label keeps growing but the bar doesn't, so it needs about twice
    /// the room.
    private var plotEndPadding: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? trailingInset * 2 : trailingInset
    }

    private var showsCurrentValue: Bool {
        !dynamicTypeSize.isAccessibilitySize
    }

    /// Label every bar, or every second, third or fourth one counting back from the current one,
    /// so the labels never run into each other.
    private var labelStride: Int {
        let count = chart.bars.count
        guard dynamicTypeSize.isAccessibilitySize else {
            return count > 6 ? 2 : 1
        }
        return count > 6 ? 4 : 2
    }

    // MARK: - Body
    var body: some View {
        let labelledKeys = Set(
            chart.bars
                .filter { $0.offsetFromCurrent % labelStride == 0 }
                .map(\.key)
        )

        Chart(chart.bars) { bar in
            BarMark(
                x: .value("Period", bar.key),
                y: .value("Volume", bar.tonnes),
                width: .ratio(0.56)
            )
            .foregroundStyle(bar.isCurrent ? Color.accent : Color.accentMuted)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4, style: .continuous))
            .annotation(position: .top, spacing: 4) {
                if bar.isCurrent, bar.tonnes > 0, showsCurrentValue {
                    Text(VolumeChartScale.tonnesText(bar.tonnes))
                        .appFont(.caption)
                        .fontWeight(.semibold)
                        .monospacedDigit()
                        .foregroundStyle(.textPrimary)
                        .fixedSize()
                }
            }
            .accessibilityLabel(bar.accessibilityLabel)
            .accessibilityValue(bar.accessibilityValue)
        }
        // A category axis labels every bar whatever values it's given, so the skipped ones get an
        // empty label.
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel(collisionResolution: .disabled) {
                    if let key = value.as(String.self),
                       labelledKeys.contains(key),
                       let bar = chart.bars.first(where: { $0.key == key }) {
                        Text(bar.label)
                            .appFont(.caption)
                            .fontWeight(bar.isCurrent ? .semibold : .regular)
                            .foregroundStyle(bar.isCurrent ? Color.textPrimary : Color.textSecondary)
                            .fixedSize()
                    }
                }
            }
        }
        // Room after the last bar, so its centred "This wk" stays inside the card's padding.
        .chartXScale(range: .plotDimension(startPadding: 0, endPadding: plotEndPadding))
        .chartYScale(domain: chart.scale.domain)
        .chartYAxis {
            AxisMarks(position: .leading, values: chart.scale.ticks) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Color.chartGrid)
                AxisValueLabel {
                    if let tick = value.as(Double.self) {
                        Text(VolumeChartScale.tonnesText(tick))
                            .appFont(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                    }
                }
            }
        }
        .frame(height: min(height, 280))
        .padding(.top, topLabelOverhang)
        .animation(.snappy, value: chart)
        .accessibilityLabel(chart.accessibilitySummary)
    }
}

// MARK: - Previews
#Preview {
    ProgressVolumeChartView(chart: ProgressVolumeChart(stats: WorkoutStats(sessions: SampleHistory.preview.sessions), range: .eightWeeks))
        .cardStyle()
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
