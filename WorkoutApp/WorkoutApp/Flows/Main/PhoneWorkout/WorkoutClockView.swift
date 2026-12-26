//
//  WorkoutClockView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutClockView
/// The workout's time, "07:12", counting up. It stands still while the workout is paused.
struct WorkoutClockView: View {

    // MARK: - Properties
    let start: Date
    let isPaused: Bool
    let elapsedTime: (Date) -> TimeInterval

    // MARK: - Body
    var body: some View {
        TimelineView(WorkoutTimelineSchedule(startDate: start, isPaused: isPaused)) { context in
            let time = elapsedTime(context.date)
            Text(Self.text(for: time))
                .accessibilityLabel("Workout time")
                .accessibilityValue(time.spokenDuration)
                .accessibilityAddTraits(.updatesFrequently)
        }
    }

    // MARK: - Private Methods
    private static func text(for time: TimeInterval) -> String {
        let duration = Duration.seconds(time.rounded(.down))
        return time < 3600
            ? duration.formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
            : duration.formatted(.time(pattern: .hourMinuteSecond))
    }
}
