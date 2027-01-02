//
//  WorkoutStats.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - WorkoutStats
/// The stats engine: every number Home, Progress, Exercise detail and Session detail show,
/// computed in memory from the stored sessions. A value type with no side effects, so previews
/// and checks can build one from any sessions, `now` and calendar.
///
/// Get the live one from `dependencyContainer.workoutStatsService.statsPublisher`, or build one
/// with `WorkoutStats(sessions:now:calendar:)`.
///
/// Rules:
/// - Weeks start on the calendar's first weekday. Weights are kilograms.
/// - A session counts on its end date (its start when it has no end), like History.
/// - Exercises are told apart by `ExerciseKey`: the definition's `id`, or the lowercased name
///   for legacy definitions.
/// - Est. 1RM is Epley (`OneRepMax`), for weighted sets of 1–12 reps.
/// - A PR is a set whose est. 1RM beats the best of every earlier session of that exercise.
///   The first session with an est. 1RM sets the baseline and has no PRs.
/// - Streaks count days with a session that has at least one logged set (`TrainingStreak`).
/// - Achievements and their unlock dates come from the sessions too (`AchievementTracker`).
struct WorkoutStats: Sendable {

    // MARK: - Properties
    /// Every session, oldest first by end date (start date when there's no end).
    let sessions: [WorkoutSession]
    let now: Date
    let calendar: Calendar

    private let historiesByKey: [ExerciseKey: ExerciseHistory]
    private let prSetIDsBySessionID: [UUID: Set<UUID>]
    private let lastDoneByTemplateID: [UUID: Date]

    /// No sessions at all.
    static let empty = WorkoutStats(sessions: [])

    // MARK: - Initializers
    init(sessions: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) {
        let sorted = sessions.sorted { ($0.sortDate, $0.id.uuidString) < ($1.sortDate, $1.id.uuidString) }
        let index = Index(sessions: sorted)
        self.sessions = sorted
        self.now = now
        self.calendar = calendar
        self.historiesByKey = index.historiesByKey
        self.prSetIDsBySessionID = index.prSetIDsBySessionID
        self.lastDoneByTemplateID = index.lastDoneByTemplateID
    }

    private init(_ other: WorkoutStats, now: Date) {
        self.sessions = other.sessions
        self.now = now
        self.calendar = other.calendar
        self.historiesByKey = other.historiesByKey
        self.prSetIDsBySessionID = other.prSetIDsBySessionID
        self.lastDoneByTemplateID = other.lastDoneByTemplateID
    }

    /// The same stats as of another moment, e.g. after midnight while the app stayed open.
    /// Cheap: nothing is recomputed until it's asked for.
    func updating(now: Date) -> WorkoutStats {
        WorkoutStats(self, now: now)
    }

    // MARK: - Totals
    /// Every session ever.
    var allTimeTotals: TrainingTotals {
        TrainingTotals(sessions: sessions)
    }

    /// The newest session with a date.
    var latestSession: WorkoutSession? {
        sessions.last { $0.hasDate }
    }

    /// Sessions whose date falls in `interval` (start included, end excluded), oldest first.
    func sessions(in interval: DateInterval) -> [WorkoutSession] {
        sessions.filter { $0.hasDate && interval.start <= $0.sortDate && $0.sortDate < interval.end }
    }

    func totals(in interval: DateInterval) -> TrainingTotals {
        TrainingTotals(sessions: sessions(in: interval))
    }

    /// This week so far against last week up to the same weekday, with a bar per day.
    /// See `WeekComparison`.
    func weekComparison() -> WeekComparison {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now),
              let lastWeekStart = calendar.date(byAdding: .weekOfYear, value: -1, to: week.start),
              let startOfTomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) else {
            let empty = DateInterval(start: now, duration: 0)
            return WeekComparison(week: empty, lastWeekToDate: empty, thisWeek: .zero, lastWeek: .zero, days: [])
        }

        // Days of this week up to and including today: 3 on the week's third day.
        let elapsedDays = calendar.dateComponents([.day], from: week.start, to: startOfTomorrow).day ?? 7
        let lastWeekEnd = calendar.date(byAdding: .day, value: elapsedDays, to: lastWeekStart) ?? week.start
        let lastWeekToDate = DateInterval(start: lastWeekStart, end: max(lastWeekStart, lastWeekEnd))
        let thisWeekToDate = DateInterval(start: week.start, end: min(max(week.start, startOfTomorrow), week.end))

        return WeekComparison(
            week: week,
            lastWeekToDate: lastWeekToDate,
            thisWeek: totals(in: thisWeekToDate),
            lastWeek: totals(in: lastWeekToDate),
            days: dailyTotals(in: week)
        )
    }

    /// This month so far against last month up to the same day of the month. When last month is
    /// shorter than today's day of the month, all of it counts. See `PeriodComparison`.
    func monthComparison() -> PeriodComparison {
        guard let month = calendar.dateInterval(of: .month, for: now),
              let lastMonthStart = calendar.date(byAdding: .month, value: -1, to: month.start),
              let lastMonth = calendar.dateInterval(of: .month, for: lastMonthStart),
              let startOfTomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) else {
            let empty = DateInterval(start: now, duration: 0)
            return PeriodComparison(bucket: .month, current: .zero, previous: .zero, previousInterval: empty)
        }

        // Days of this month up to and including today: 9 on the 9th.
        let elapsedDays = calendar.dateComponents([.day], from: month.start, to: startOfTomorrow).day ?? 0
        let sameDayLastMonth = calendar.date(byAdding: .day, value: elapsedDays, to: lastMonth.start) ?? lastMonth.end
        let lastMonthToDate = DateInterval(start: lastMonth.start, end: min(max(lastMonth.start, sameDayLastMonth), lastMonth.end))
        let thisMonthToDate = DateInterval(start: month.start, end: min(max(month.start, startOfTomorrow), month.end))

        return PeriodComparison(
            bucket: .month,
            current: totals(in: thisMonthToDate),
            previous: totals(in: lastMonthToDate),
            previousInterval: lastMonthToDate
        )
    }

    /// The change line under Progress's volume chart: this week against last week for the week
    /// ranges (as `weekComparison()`), this month against last month for the month ranges, each
    /// up to the same point.
    func volumeComparison(for range: StatsRange) -> PeriodComparison {
        switch range.bucket {
        case .week:
            let week = weekComparison()
            return PeriodComparison(
                bucket: .week,
                current: week.thisWeek,
                previous: week.lastWeek,
                previousInterval: week.lastWeekToDate
            )
        case .month:
            return monthComparison()
        }
    }

    /// A bar per day of `interval`, first day first.
    func dailyTotals(in interval: DateInterval) -> [PeriodTotals] {
        var days: [PeriodTotals] = []
        var dayStart = calendar.startOfDay(for: interval.start)
        while dayStart < interval.end, let day = calendar.dateInterval(of: .day, for: dayStart) {
            days.append(PeriodTotals(interval: day, totals: totals(in: day)))
            dayStart = day.end
        }
        return days
    }

    /// The last `count` weeks, oldest first, ending with the current week.
    func weeklyTotals(weeks count: Int) -> [PeriodTotals] {
        periodTotals(of: .weekOfYear, count: count)
    }

    /// The last `count` months, oldest first, ending with the current month.
    func monthlyTotals(months count: Int) -> [PeriodTotals] {
        periodTotals(of: .month, count: count)
    }

    /// Progress's volume chart: weekly bars for 4 and 8 weeks, monthly for 6 months and 1 year.
    func volumeChart(for range: StatsRange) -> [PeriodTotals] {
        switch range.bucket {
        case .week: weeklyTotals(weeks: range.bucketCount)
        case .month: monthlyTotals(months: range.bucketCount)
        }
    }

    // MARK: - Exercises
    /// Every exercise ever done, most recently done first: e.g. "Recently trained".
    var exerciseHistories: [ExerciseHistory] {
        historiesByKey.values.sorted { lhs, rhs in
            (lhs.lastDone, rhs.definition.name) > (rhs.lastDone, lhs.definition.name)
        }
    }

    func history(for key: ExerciseKey) -> ExerciseHistory? {
        historiesByKey[key]
    }

    func history(for definition: ExerciseDefinition) -> ExerciseHistory? {
        historiesByKey[ExerciseKey(definition)]
    }

    /// When the exercise was last done, or `nil` if never.
    func lastDone(_ definition: ExerciseDefinition) -> Date? {
        history(for: definition)?.lastDone
    }

    /// The PR sets of a session (by `PerformedSet.id`), for the badges in its set tables.
    func prSetIDs(inSessionWithID sessionID: UUID) -> Set<UUID> {
        prSetIDsBySessionID[sessionID] ?? []
    }

    /// One exercise in one session, as the engine saw it: its sets (merged when the workout lists
    /// the exercise twice) and the earlier best they had to beat. Ask it `isPR(_:)` for each set
    /// to badge them by position, which stays right when two sets share an id. `nil` when the
    /// session has no date or the exercise no sets.
    func record(of definition: ExerciseDefinition, inSessionWithID sessionID: UUID) -> ExerciseSessionRecord? {
        history(for: definition)?.records.last { $0.sessionID == sessionID }
    }

    /// The exercise with the largest est. 1RM gain in `interval`, among exercises with at least
    /// 3 sessions there that have an est. 1RM. `nil` when nothing improved.
    ///
    /// The gain is the best est. 1RM in the interval minus the best before it, so a lighter week
    /// at the start of the range doesn't look like progress. A lift first done inside the interval
    /// is measured from its first session.
    func fastestImprovingLift(in interval: DateInterval) -> LiftImprovement? {
        var fastest: LiftImprovement?
        for history in historiesByKey.values {
            let estimates = history.records
                .filter { interval.start <= $0.date && $0.date < interval.end }
                .compactMap(\.estimatedOneRepMax)
            let bestBefore = history.records
                .filter { $0.date < interval.start }
                .compactMap(\.estimatedOneRepMax)
                .max()
            guard estimates.count >= 3,
                  let baseline = bestBefore ?? estimates.first,
                  let best = estimates.max(),
                  best > baseline else {
                continue
            }

            let candidate = LiftImprovement(
                key: history.key,
                definition: history.definition,
                baselineEstimatedOneRepMax: baseline,
                bestEstimatedOneRepMax: best,
                sessionCount: estimates.count
            )
            if let current = fastest,
               (current.gain, candidate.definition.name) >= (candidate.gain, current.definition.name) {
                continue
            }
            fastest = candidate
        }
        return fastest
    }

    func fastestImprovingLift(for range: StatsRange) -> LiftImprovement? {
        fastestImprovingLift(in: range.interval(now: now, calendar: calendar))
    }

    // MARK: - Muscle Groups
    /// Sets per muscle group in `interval`, most first; every group is listed, even at zero.
    /// Only primary muscles count, a set counts once per group, and exercises with no muscles
    /// (legacy ones) are left out.
    func setsByMuscleGroup(in interval: DateInterval) -> [MuscleGroupSetCount] {
        var counts: [MuscleGroupCategory: Int] = [:]
        for session in sessions(in: interval) {
            for performed in session.performedExercises {
                for category in performed.exercise.definition.primaryMuscleGroupCategories {
                    counts[category, default: 0] += performed.sets.count
                }
            }
        }

        let order = MuscleGroupCategory.allCases
        return order
            .map { MuscleGroupSetCount(category: $0, setCount: counts[$0] ?? 0) }
            .sorted { lhs, rhs in
                if lhs.setCount != rhs.setCount {
                    return lhs.setCount > rhs.setCount
                }
                return (order.firstIndex(of: lhs.category) ?? 0) < (order.firstIndex(of: rhs.category) ?? 0)
            }
    }

    func setsByMuscleGroup(for range: StatsRange) -> [MuscleGroupSetCount] {
        setsByMuscleGroup(in: range.interval(now: now, calendar: calendar))
    }

    // MARK: - Templates
    /// When a workout was last done, matched on the template `id` its sessions carry.
    func lastDone(templateID: UUID) -> Date? {
        lastDoneByTemplateID[templateID]
    }

    /// A workout's sessions, oldest first, matched on the template `id` they carry like
    /// `lastDone(templateID:)`. Sessions without a date are left out, as everywhere else.
    func sessions(ofTemplateID templateID: UUID) -> [WorkoutSession] {
        sessions.filter { $0.hasDate && $0.workoutTemplate.id == templateID }
    }

    /// The sets of these workouts' exercises from the last session each was done in, whichever workout it
    /// was part of.
    func lastTimeSets(for workouts: [Workout]) -> LastTimeSets {
        lastTimeSets(of: Set(workouts.flatMap(\.exercises).map(\.key)))
    }

    /// The same for every exercise that was ever done, for the ones added to a freestyle workout.
    func lastTimeSetsOfAllExercises() -> LastTimeSets {
        lastTimeSets(of: Set(historiesByKey.keys))
    }

    private func lastTimeSets(of keys: Set<ExerciseKey>) -> LastTimeSets {
        let sets = keys.compactMap { key in
            history(for: key).map { history in
                (key, history.latestRecord.sets.map { LastTimeSet(reps: $0.reps, weight: $0.weight) })
            }
        }
        return LastTimeSets(Dictionary(uniqueKeysWithValues: sets))
    }

    // MARK: - Streak
    /// The current and longest streak, and the last day to train. See `TrainingStreak`.
    func trainingStreak() -> TrainingStreak {
        TrainingStreak(trainingDates: trainingDates, now: now, calendar: calendar)
    }

    /// The starts of the days with a workout that counts for the streak.
    func trainingDays(in interval: DateInterval) -> Set<Date> {
        Set(trainingDates.map { calendar.startOfDay(for: $0) }.filter { interval.contains($0) && $0 < interval.end })
    }

    /// A moment in each workout that counts for the streak.
    private var trainingDates: [Date] {
        sessions.filter { $0.hasDate && $0.hasLoggedSets }.map(\.sortDate)
    }

    /// The latest streak's workouts and how many there are in all. For the Watch, which works out the streak
    /// itself. When the streak is over, its last workout is enough to tell.
    func latestTrainingHistory() -> TrainingHistory {
        let streak = trainingStreak()
        let firstDay = streak.current?.firstDay ?? streak.lastTrainingDay ?? .distantFuture
        return TrainingHistory(
            workoutDates: trainingDates.filter { $0 >= firstDay }.sorted(),
            workoutCount: loggedWorkoutCount
        )
    }

    /// How hot the streak burns. See `StreakHeat`.
    func streakHeat() -> StreakHeat {
        StreakHeat(streak: trainingStreak())
    }

    /// Workouts with at least one logged set, which is what makes the dragon grow.
    var loggedWorkoutCount: Int {
        sessions.count { $0.hasLoggedSets }
    }

    var dragonStage: DragonStage {
        DragonStage(workoutCount: loggedWorkoutCount)
    }

    /// The stage without these sessions.
    func dragonStage(without sessionIDs: Set<UUID>) -> DragonStage {
        DragonStage(workoutCount: sessions.count { $0.hasLoggedSets && !sessionIDs.contains($0.id) })
    }

    // MARK: - Achievements
    /// Every achievement with its progress and, once earned, the workout that unlocked it, in
    /// `Achievement`'s order. The rules are in `AchievementTracker`.
    ///
    /// Counts sessions with a date and at least one logged set. Like the streak, it leaves out
    /// days after today.
    func achievements() -> [AchievementProgress] {
        let today = calendar.dateInterval(of: .day, for: now)
        var tracker = AchievementTracker(histories: historiesByKey.values, calendar: calendar)
        for session in sessions where session.hasDate && session.hasLoggedSets {
            if let today, session.sortDate >= today.end { break }
            tracker.add(session)
        }
        return tracker.progress(now: now)
    }

    /// What the unlocked achievements gave the dragon to wear.
    func unlockedRewards() -> Set<AchievementReward> {
        Set(achievements().filter(\.isUnlocked).compactMap(\.achievement.reward))
    }

    // MARK: - Private Methods
    private func periodTotals(of component: Calendar.Component, count: Int) -> [PeriodTotals] {
        guard count > 0, let current = calendar.dateInterval(of: component, for: now) else { return [] }
        return (0..<count).reversed().compactMap { offset in
            guard let start = calendar.date(byAdding: component, value: -offset, to: current.start),
                  let interval = calendar.dateInterval(of: component, for: start) else {
                return nil
            }
            return PeriodTotals(interval: interval, totals: totals(in: interval))
        }
    }
}

// MARK: - Index
private extension WorkoutStats {

    /// What's computed once per set of sessions: each exercise's history with its PRs, and when
    /// each template was last done.
    struct Index {

        // MARK: - Properties
        private(set) var historiesByKey: [ExerciseKey: ExerciseHistory] = [:]
        private(set) var prSetIDsBySessionID: [UUID: Set<UUID>] = [:]
        private(set) var lastDoneByTemplateID: [UUID: Date] = [:]

        // MARK: - Initializers
        /// `sessions` must be oldest first.
        init(sessions: [WorkoutSession]) {
            var recordsByKey: [ExerciseKey: [ExerciseSessionRecord]] = [:]
            var bestByKey: [ExerciseKey: Double] = [:]

            for session in sessions where session.hasDate {
                lastDoneByTemplateID[session.workoutTemplate.id] = session.sortDate

                for (key, definition, sets) in Self.setsByExercise(in: session) {
                    let previousBest = bestByKey[key]
                    let record = ExerciseSessionRecord(
                        sessionID: session.id,
                        date: session.sortDate,
                        definition: definition,
                        sets: sets,
                        previousBestEstimatedOneRepMax: previousBest
                    )
                    recordsByKey[key, default: []].append(record)

                    if let sessionBest = record.estimatedOneRepMax {
                        bestByKey[key] = max(previousBest ?? sessionBest, sessionBest)
                    }
                    if record.isPR {
                        prSetIDsBySessionID[session.id, default: []].formUnion(record.prSetIDs)
                    }
                }
            }

            historiesByKey = recordsByKey.mapValues { records in
                ExerciseHistory(key: ExerciseKey(records[0].definition), records: records)
            }
        }

        // MARK: - Private Methods
        /// The session's sets grouped by exercise, in the order the exercises first appear.
        /// An exercise listed twice has its sets merged; exercises with no sets are skipped.
        private static func setsByExercise(
            in session: WorkoutSession
        ) -> [(key: ExerciseKey, definition: ExerciseDefinition, sets: [PerformedSet])] {
            var order: [ExerciseKey] = []
            var grouped: [ExerciseKey: (definition: ExerciseDefinition, sets: [PerformedSet])] = [:]

            for performed in session.performedExercises where !performed.sets.isEmpty {
                let key = performed.exercise.key
                if grouped[key] == nil {
                    order.append(key)
                    grouped[key] = (performed.exercise.definition, [])
                }
                grouped[key]?.sets.append(contentsOf: performed.sets)
            }

            return order.compactMap { key in
                grouped[key].map { (key, $0.definition, $0.sets) }
            }
        }
    }
}

// MARK: - WorkoutSession
private extension WorkoutSession {
    /// Sessions without any date can't be placed on a calendar or in a history.
    var hasDate: Bool {
        startDate != nil || endDate != nil
    }
}
