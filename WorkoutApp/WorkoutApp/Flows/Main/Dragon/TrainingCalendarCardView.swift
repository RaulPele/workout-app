//
//  TrainingCalendarCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - TrainingCalendarCardView
/// The last four weeks as a grid, a row for each week: the days with a workout filled in, and an
/// outline around today.
struct TrainingCalendarCardView: View {

    // MARK: - Properties
    let calendar: TrainingCalendar

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CardHeaderView(title: "Last 4 weeks", subtitle: calendar.summaryText)

            TrainingCalendarGridView(calendar: calendar)
                // A picture more than text: past this size the days would have no room left.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)

            HStack(spacing: 16) {
                TrainingCalendarLegendView(title: "Workout", color: .accent)
                TrainingCalendarLegendView(title: "Rest day", color: .track)
            }
            .padding(.top, 4)
        }
        .cardStyle()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last 4 weeks")
        .accessibilityValue(calendar.accessibilityValue)
    }
}

// MARK: - TrainingCalendarGridView
/// The weekdays over the weeks, each week with the day it starts on in front.
private struct TrainingCalendarGridView: View {
    let calendar: TrainingCalendar

    @ScaledMetric(relativeTo: .footnote) private var labelWidth: CGFloat = 46

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Color.clear
                    .frame(width: labelWidth, height: 1)

                ForEach(calendar.weekdayLabels.indices, id: \.self) { index in
                    Text(calendar.weekdayLabels[index])
                        .frame(maxWidth: .infinity)
                }
            }

            ForEach(calendar.weeks) { week in
                HStack(spacing: 6) {
                    Text(week.label)
                        .monospacedDigit()
                        .minimumScaleFactor(0.7)
                        .frame(width: labelWidth, alignment: .leading)

                    ForEach(week.days) { day in
                        TrainingCalendarDayView(day: day)
                    }
                }
            }
        }
        .appFont(.caption)
        .lineLimit(1)
        .foregroundStyle(.textSecondary)
    }
}

// MARK: - TrainingCalendarDayView
private struct TrainingCalendarDayView: View {
    let day: TrainingCalendar.Day

    private var fill: Color {
        if day.hasWorkout { return .accent }
        return day.isUpcoming ? .clear : .track
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)

        shape
            .fill(fill)
            .frame(height: 32)
            .overlay {
                if day.isUpcoming {
                    shape.strokeBorder(Color.border, lineWidth: 1)
                }
            }
            .overlay {
                if day.isToday {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .strokeBorder(Color.textPrimary, lineWidth: 2)
                        .padding(-3)
                }
            }
    }
}

// MARK: - TrainingCalendarLegendView
private struct TrainingCalendarLegendView: View {
    let title: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(color)
                .frame(width: 12, height: 12)

            Text(title)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
        }
    }
}

// MARK: - Previews
#Preview {
    // Tuesday 22 December 2026.
    let now = Date(timeIntervalSince1970: 1_797_951_600)
    TrainingCalendarCardView(
        calendar: TrainingCalendar(stats: WorkoutStats(sessions: SampleHistory(weeks: 12, now: now).sessions, now: now))
    )
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
