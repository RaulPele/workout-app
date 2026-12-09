//
//  ExerciseProgressChartView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Charts
import SwiftUI

// MARK: - ExerciseProgressChartView
/// An accent line and soft area through a point per session, with the latest point marked and
/// labelled ("96 kg"), gridlines on round values and month names along the bottom.
struct ExerciseProgressChartView: View {

    // MARK: - Properties
    let chart: ExerciseProgressChart

    @ScaledMetric(relativeTo: .footnote) private var height: CGFloat = 170
    /// The top tick's label is centred on the top gridline, so half of it sticks up out of the
    /// chart's frame. This keeps it clear of the card's header at every text size.
    @ScaledMetric(relativeTo: .caption) private var topLabelOverhang: CGFloat = 8

    // MARK: - Body
    var body: some View {
        Chart {
            ForEach(chart.points) { point in
                AreaMark(
                    x: .value("Date", point.date),
                    yStart: .value("Baseline", chart.scale.domain.lowerBound),
                    yEnd: .value(chart.valueName, point.value)
                )
                .foregroundStyle(Color.accent.opacity(0.1))
                .accessibilityHidden(true)

                LineMark(
                    x: .value("Date", point.date),
                    y: .value(chart.valueName, point.value)
                )
                .foregroundStyle(Color.accent)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .accessibilityLabel(point.date.formatted(.dateTime.day().month(.wide)))
                .accessibilityValue(chart.valueText(point.value))
            }

            if let latest = chart.points.last {
                PointMark(
                    x: .value("Date", latest.date),
                    y: .value(chart.valueName, latest.value)
                )
                .symbol {
                    Circle()
                        .fill(Color.accent)
                        .stroke(Color.surface, lineWidth: 2)
                        .frame(width: ExerciseChartValueLabel.dotSize, height: ExerciseChartValueLabel.dotSize)
                }
                .accessibilityHidden(true)
            }
        }
        // The latest value's label is placed from the proxy rather than with `.annotation`, which
        // puts it well above the dot when the point uses a custom symbol.
        .chartOverlay { proxy in
            GeometryReader { geometry in
                if let latest = chart.points.last,
                   let plotAnchor = proxy.plotFrame,
                   let position = proxy.position(for: (x: latest.date, y: latest.value)) {
                    let plot = geometry[plotAnchor]
                    ExerciseChartValueLabel(
                        text: chart.valueText(latest.value),
                        point: CGPoint(x: plot.minX + position.x, y: plot.minY + position.y),
                        bounds: plot
                    )
                }
            }
        }
        .chartXScale(domain: chart.window)
        .chartYScale(domain: chart.scale.domain)
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { value in
                AxisValueLabel {
                    if let date = value.as(Date.self) {
                        Text(date, format: .dateTime.month(.abbreviated))
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: chart.scale.ticks) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Color.chartGrid)
                AxisValueLabel {
                    if let tick = value.as(Double.self) {
                        Text(chart.tickText(tick))
                            .appFont(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                    }
                }
            }
        }
        .frame(height: min(height, 300))
        .padding(.top, topLabelOverhang)
        .accessibilityLabel(chart.accessibilitySummary)
    }
}

// MARK: - Previews
#Preview {
    let now = Date.now
    let start = Calendar.current.date(byAdding: .weekOfYear, value: -12, to: now) ?? now
    let values: [Double] = [84, 85, 87, 86, 88, 90, 90, 91, 93, 93, 93, 96]
    let points = values.enumerated().map { index, value in
        ExerciseChartPoint(
            id: UUID(),
            date: Calendar.current.date(byAdding: .day, value: index * 7 + 3, to: start) ?? now,
            value: value
        )
    }

    ExerciseProgressChartView(chart: ExerciseProgressChart(metric: .estimatedOneRepMax, points: points, window: start...now))
        .cardStyle()
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
