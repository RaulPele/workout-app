//
//  SessionDetailViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Foundation
import Observation

// MARK: - SessionDetailViewModel
@MainActor
@Observable
final class SessionDetailViewModel {

    // MARK: - Properties
    let session: WorkoutSession

    var title: String {
        session.workoutTemplate.name
    }

    /// "Sunday 6 December · 18:02–18:56"
    var dateText: String? {
        guard let start = session.startDate else { return nil }
        let day = start.formatted(.dateTime.weekday(.wide).day().month(.wide))
        guard let end = session.endDate else {
            return "\(day) · \(start.formatted(date: .omitted, time: .shortened))"
        }
        return "\(day) · \((start..<max(start, end)).formatted(.interval.hour().minute()))"
    }

    /// Duration, sets and volume, then the two HealthKit totals.
    var stats: [SessionStat] {
        [
            SessionStat(label: "Duration", value: session.resolvedDuration?.clockFormatted),
            SessionStat(label: "Sets", value: setsText),
            SessionStat(label: "Volume", value: session.volume > 0 ? session.volume.volumeFormatted : nil),
            SessionStat(label: "Avg heart rate", value: Self.healthValue(session.averageHeartRate).map { "\($0) bpm" }),
            SessionStat(label: "Active calories", value: Self.healthValue(session.activeCalories).map { "\($0) kcal" })
        ]
    }

    // MARK: - Initializers
    init(session: WorkoutSession) {
        self.session = session
    }

    // MARK: - Private
    /// "18" when every planned set was logged, "17/18" when the session stopped short.
    private var setsText: String {
        let completed = session.completedSetCount
        let planned = session.plannedSetCount
        return completed < planned ? "\(completed)/\(planned)" : "\(completed)"
    }

    /// `nil` when HealthKit has nothing for this session, e.g. the watch couldn't save it.
    /// The `HKWorkout` extensions turn missing statistics into 0, so treat 0 like nil.
    private static func healthValue(_ value: Int?) -> Int? {
        guard let value, value > 0 else { return nil }
        return value
    }
}
