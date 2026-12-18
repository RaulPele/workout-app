//
//  WorkoutTemplateCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 30.05.2023.
//

import SwiftUI

// MARK: - WorkoutTemplateCardView
/// A workout template as a card: its name and when it was last done, its counts and the first
/// few exercises.
struct WorkoutTemplateCardView: View {

    // MARK: - Properties
    let workout: Workout
    /// "Today", "Fri 4 Dec", "Not done yet". `nil` until the sessions have loaded, so the card
    /// never flashes "Not done yet" for a workout that has been done.
    var lastDone: LastDoneLabel?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        // At accessibility sizes the date goes under the name, which needs the whole width.
        let titleLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))

        VStack(alignment: .leading, spacing: 4) {
            titleLayout {
                Text(workout.name)
                    .appFont(.title)
                    .foregroundStyle(.textPrimary)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let lastDone {
                    Text(lastDone.text)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                        .fixedSize(horizontal: !dynamicTypeSize.isAccessibilitySize, vertical: false)
                        .contentTransition(.opacity)
                        .accessibilityLabel(lastDone.accessibilityLabel)
                }
            }

            Text(workout.countsSummary)
                .monospacedDigit()
                .appFont(.body)
                .foregroundStyle(.textPrimary)

            if !workout.exercises.isEmpty {
                Text(workout.exercisePreview())
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .lineLimit(1)
            }
        }
        .multilineTextAlignment(.leading)
        .animation(.snappy, value: lastDone)
        .cardStyle(padding: CardStyle.rowPadding)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews
#Preview {
    let now = Date.now
    let calendar = Calendar.current
    let lastWeek = calendar.date(byAdding: .day, value: -6, to: now)
    let lastYear = calendar.date(byAdding: .year, value: -1, to: now)

    VStack(spacing: 10) {
        WorkoutTemplateCardView(
            workout: .mockedWorkoutTemplate,
            lastDone: LastDoneLabel(date: now, now: now, calendar: calendar)
        )
        WorkoutTemplateCardView(
            workout: .mockedWorkoutTemplate2(),
            lastDone: LastDoneLabel(date: lastWeek, now: now, calendar: calendar)
        )
        WorkoutTemplateCardView(
            workout: .mockedWorkoutTemplate2(),
            lastDone: LastDoneLabel(date: lastYear, now: now, calendar: calendar)
        )
        WorkoutTemplateCardView(workout: .mockedWorkoutTemplate, lastDone: .notDoneYet)
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
