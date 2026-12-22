//
//  AchievementTracker.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - AchievementTracker
/// Works out the achievements by replaying workouts in the order they happened, and keeps the one
/// that first took each achievement to its target.
///
/// Add every workout that counts, oldest first, then ask for `progress(now:)`. It never looks at
/// what came after a workout, so waiting can't take an unlock away; only deleting or editing
/// sessions can.
///
/// Rules:
/// - Streaks follow `TrainingStreak`. A length can jump past a target, so "at least" unlocks it.
/// - PRs count once per lift per workout, however many of its sets beat the earlier best.
/// - Level Up compares a lift's est. 1RM with the one from the first workout that had one.
/// - A week is full when every `MuscleGroupCategory` got a set, primary muscles only. The workout
///   that adds the last group fills it.
struct AchievementTracker {

    // MARK: - StrengthGain
    /// What one workout did for the lifts in it.
    private struct StrengthGain {
        /// Lifts with a PR.
        var prCount = 0
        /// The most any of its lifts is up from its first est. 1RM: 0.4 is 40%.
        var bestGain = 0.0
    }

    // MARK: - Properties
    private let calendar: Calendar
    private let gainsBySessionID: [UUID: StrengthGain]
    private var unlocks: [Achievement: AchievementProgress.Unlock] = [:]

    private var workoutCount = 0
    private var volume = 0.0
    private var prCount = 0
    private var bestGain = 0.0
    private var streak: TrainingStreak.Run?
    private var longestStreak = 0
    /// The week of the latest workout, and the muscle groups trained in it.
    private var week: DateInterval?
    private var weekGroups: Set<MuscleGroupCategory> = []
    /// The latest full week, and how many full weeks in a row it makes.
    private var fullWeek: DateInterval?
    private var fullWeekCount = 0

    // MARK: - Initializers
    /// - Parameter histories: every exercise's history, for the PRs and gains of each workout.
    init(histories: some Sequence<ExerciseHistory>, calendar: Calendar) {
        self.calendar = calendar

        var gains: [UUID: StrengthGain] = [:]
        for history in histories {
            var firstEstimate: Double?
            for record in history.records {
                guard let estimate = record.estimatedOneRepMax else { continue }
                let first = firstEstimate ?? estimate
                firstEstimate = first

                var gain = gains[record.sessionID] ?? StrengthGain()
                gain.prCount += record.isPR ? 1 : 0
                gain.bestGain = max(gain.bestGain, estimate / first - 1)
                gains[record.sessionID] = gain
            }
        }
        gainsBySessionID = gains
    }

    // MARK: - Public Methods
    /// `session` must have a date and be no older than the ones before it.
    mutating func add(_ session: WorkoutSession) {
        workoutCount += 1
        volume += session.volume
        addStrength(of: session)
        addTrainingDay(session.sortDate)
        addMuscleGroups(of: session)

        for achievement in Achievement.allCases where unlocks[achievement] == nil {
            // A hair under counts, so 100 kg to 140 kg is a 40% gain whatever the rounding.
            if value(of: achievement) >= achievement.target * (1 - 1e-9) {
                unlocks[achievement] = AchievementProgress.Unlock(date: session.sortDate, sessionID: session.id)
            }
        }
    }

    /// Every achievement, in `Achievement`'s order. `now` decides which week is the current one.
    func progress(now: Date) -> [AchievementProgress] {
        Achievement.allCases.map { achievement in
            let unlock = unlocks[achievement]
            let value = currentValue(of: achievement, now: now)
            return AchievementProgress(
                achievement: achievement,
                value: unlock == nil ? value : max(value, achievement.target),
                unlock: unlock
            )
        }
    }

    // MARK: - Values
    /// As of the latest workout added.
    private func value(of achievement: Achievement) -> Double {
        switch achievement {
        case .warmedUp, .regular, .oldHand: Double(workoutCount)
        case .heavyHaul: volume
        case .kindling, .slowBurn, .eternalFlame: Double(longestStreak)
        case .newBest, .recordBreaker: Double(prCount)
        case .levelUp: bestGain
        case .fullSet: Double(weekGroups.count)
        case .wellRounded: Double(fullWeekCount)
        }
    }

    /// As of `now`: groups from an earlier week don't count towards this one, and a run of full
    /// weeks is over once a whole week went by without filling. This week still can.
    private func currentValue(of achievement: Achievement, now: Date) -> Double {
        switch achievement {
        case .fullSet:
            guard let week, now < week.end else { return 0 }
        case .wellRounded:
            guard let fullWeek,
                  let currentWeek = calendar.dateInterval(of: .weekOfYear, for: now),
                  fullWeek.end >= currentWeek.start else {
                return 0
            }
        default:
            break
        }
        return value(of: achievement)
    }

    // MARK: - Private Methods
    private mutating func addStrength(of session: WorkoutSession) {
        guard let gain = gainsBySessionID[session.id] else { return }
        prCount += gain.prCount
        bestGain = max(bestGain, gain.bestGain)
    }

    private mutating func addTrainingDay(_ date: Date) {
        let day = calendar.startOfDay(for: date)
        let run = streak?.extended(to: day, calendar: calendar) ?? TrainingStreak.Run(day: day)
        streak = run
        longestStreak = max(longestStreak, run.length)
    }

    private mutating func addMuscleGroups(of session: WorkoutSession) {
        if week.map({ session.sortDate >= $0.end }) ?? true {
            week = calendar.dateInterval(of: .weekOfYear, for: session.sortDate)
            weekGroups = []
        }

        let wasFull = weekGroups.count == MuscleGroupCategory.allCases.count
        for performed in session.performedExercises where !performed.sets.isEmpty {
            weekGroups.formUnion(performed.exercise.definition.primaryMuscleGroupCategories)
        }

        guard !wasFull, weekGroups.count == MuscleGroupCategory.allCases.count, let week else { return }
        fullWeekCount = fullWeek?.end == week.start ? fullWeekCount + 1 : 1
        fullWeek = week
    }
}
