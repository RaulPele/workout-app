//
//  ProgressContent.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - ProgressContent
/// Everything the Progress screen shows for one range, worked out from the stats in one go.
struct ProgressContent: Equatable {

    // MARK: - Properties
    let range: StatsRange
    /// `false` when no session has ever been logged: the whole screen is an empty state.
    let hasSessions: Bool
    /// `false` when the range has no sessions: the cards give way to a message.
    let hasSessionsInRange: Bool
    /// The fastest-improving lift, or `nil` when no lift with 3 sessions in the range improved.
    let insight: ProgressInsight?
    let volumeChart: ProgressVolumeChart
    /// All six groups, most sets first.
    let muscleGroups: [MuscleGroupSetCount]
    /// The newest session's date, for the empty range's message.
    let latestSessionDate: Date?

    // MARK: - Computed Properties
    /// "No sessions in the last 4 weeks"
    var emptyRangeTitle: String {
        "No sessions in the \(range.lastPeriodTitle.lowercased())"
    }

    /// "Your last session was on 3 Aug 2026. Pick a longer range to see it."
    var emptyRangeMessage: String {
        guard let latestSessionDate else {
            return "Sessions you finish on your Apple Watch show up here."
        }
        let date = latestSessionDate.formatted(.dateTime.day().month(.abbreviated).year())
        let longer = range == StatsRange.allCases.last ? "" : " Pick a longer range to see it."
        return "Your last session was on \(date).\(longer)"
    }

    // MARK: - Initializers
    init(stats: WorkoutStats, range: StatsRange) {
        let interval = range.interval(now: stats.now, calendar: stats.calendar)

        self.range = range
        hasSessions = !stats.sessions.isEmpty
        hasSessionsInRange = !stats.sessions(in: interval).isEmpty
        insight = stats.fastestImprovingLift(in: interval).map { ProgressInsight(improvement: $0, range: range) }
        volumeChart = ProgressVolumeChart(stats: stats, range: range)
        muscleGroups = stats.setsByMuscleGroup(in: interval)
        latestSessionDate = stats.latestSession?.sortDate
    }
}
