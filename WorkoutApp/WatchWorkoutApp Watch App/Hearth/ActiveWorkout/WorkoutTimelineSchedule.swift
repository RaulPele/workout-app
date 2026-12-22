//
//  WorkoutTimelineSchedule.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WorkoutTimelineSchedule
/// Updates a running workout's time: once a second, or fast enough for hundredths while the screen is
/// fully on. Stops while the workout is paused.
struct WorkoutTimelineSchedule: TimelineSchedule {

    // MARK: - Properties
    let startDate: Date
    let isPaused: Bool
    var showsHundredths = false

    // MARK: - Public Methods
    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        let interval = showsHundredths && mode != .lowFrequency ? 1.0 / 30.0 : 1.0
        var baseSchedule = PeriodicTimelineSchedule(from: self.startDate, by: interval)
            .entries(from: startDate, mode: mode)
        var isFirst = true

        return AnyIterator<Date> {
            // One entry even when paused, so the time shows.
            guard isFirst || !isPaused else { return nil }
            isFirst = false
            return baseSchedule.next()
        }
    }
}
