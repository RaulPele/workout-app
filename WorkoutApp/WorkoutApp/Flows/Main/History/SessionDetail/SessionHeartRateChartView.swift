//
//  SessionHeartRateChartView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Charts
import SwiftUI

// MARK: - SessionHeartRateChartView
/// An accent line through each minute's average heart rate, with round gridlines labelled on the
/// leading side and minutes from the start along the bottom.
struct SessionHeartRateChartView: View {

    // MARK: - Properties
    let chart: SessionHeartRateChart

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .footnote) private var height: CGFloat = 110
    /// The top gridline's label is centred on it; this keeps it clear of the card's header at
    /// every text size.
    @ScaledMetric(relativeTo: .caption) private var topLabelOverhang: CGFloat = 4

    // MARK: - Body
    var body: some View {
        let isSparse = dynamicTypeSize.isAccessibilitySize
        let minuteTicks = chart.minuteTicks(isSparse: isSparse)

        Chart {
            ForEach(chart.points) { point in
                LineMark(
                    x: .value("Minute", point.minute),
                    y: .value("Heart rate", point.bpm)
                )
                .foregroundStyle(Color.accent)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .accessibilityLabel(SessionHeartRateChart.minuteText(point.minute))
                .accessibilityValue("\(SessionHeartRateChart.bpmText(point.bpm)) beats per minute")
            }

            // A line needs two points; a one-minute session still shows its reading.
            if chart.points.count == 1, let point = chart.points.first {
                PointMark(
                    x: .value("Minute", point.minute),
                    y: .value("Heart rate", point.bpm)
                )
                .foregroundStyle(Color.accent)
                .accessibilityHidden(true)
            }
        }
        .chartXScale(domain: 0...chart.durationMinutes)
        .chartYScale(domain: chart.scale.domain)
        .chartXAxis {
            AxisMarks(values: minuteTicks) { value in
                if let minute = value.as(Double.self) {
                    // "0 min" starts at the plot's edge and a label near the end finishes at its
                    // tick, so neither hangs past the plot. On a continuous axis a label starts at
                    // its tick, so the ones in between are shifted back by half their width.
                    let isStart = minute == 0
                    let isEnd = !isStart && chart.isNearEnd(minute, isSparse: isSparse)
                    let isCentred = !isStart && !isEnd
                    AxisValueLabel(
                        anchor: isEnd ? .topTrailing : .topLeading,
                        collisionResolution: .disabled,
                        horizontalSpacing: 0
                    ) {
                        Text(SessionHeartRateChart.minuteText(minute))
                            .appFont(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                            .visualEffect { content, geometry in
                                content.offset(x: isCentred ? -geometry.size.width / 2 : 0)
                            }
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: chart.scale.ticks) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Color.chartGrid)
                AxisValueLabel {
                    if let bpm = value.as(Double.self) {
                        Text(SessionHeartRateChart.bpmText(bpm))
                            .appFont(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                    }
                }
            }
        }
        .frame(height: min(height, 220))
        .padding(.top, topLabelOverhang)
        .accessibilityLabel(chart.accessibilitySummary)
    }
}

// MARK: - Previews
#Preview {
    let session = WorkoutSession.mockedHistory.first { $0.averageHeartRate != nil } ?? .mocked1
    if let chart = SessionHeartRateChart(samples: SampleHeartRateCurve.samples(for: session), session: session) {
        SessionHeartRateChartView(chart: chart)
            .cardStyle()
            .padding(20)
            .frame(maxHeight: .infinity)
            .background(Color.appBackground)
    }
}
