//
//  RestClockView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - RestClockView
/// Redraws `content` once a second with the time left of the rest. It stands still while the workout is paused.
struct RestClockView<Content: View>: View {

    // MARK: - Properties
    let start: Date
    let isPaused: Bool
    let remaining: (Date) -> TimeInterval
    @ViewBuilder let content: (TimeInterval) -> Content

    // MARK: - Body
    var body: some View {
        TimelineView(WorkoutTimelineSchedule(startDate: start, isPaused: isPaused)) { context in
            // The ticks land right on the second; without the margin, rounding could show the one after.
            content((remaining(context.date) + 0.05).rounded(.down))
        }
    }
}
