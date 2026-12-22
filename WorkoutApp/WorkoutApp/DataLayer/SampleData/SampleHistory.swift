//
//  SampleHistory.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - SampleHistory
/// Realistic, repeatable training data: Push/Pull/Legs workouts made of catalog exercises, and
/// weeks of sessions from them ending today. The same seed gives the same workouts and sessions
/// (IDs included), shifted to end on the day it runs.
///
/// It feeds SwiftUI previews and the mocked repositories (through `preview`) and the DEBUG
/// developer screen. The sessions have:
/// - 3–4 sessions a week at varied times of day, rotating through the workouts
/// - weights that grow week by week, a lighter week every seven weeks and one missed week
/// - rest times, heart rate and calories in realistic ranges
/// - a few sessions without heart rate or calories (always the third newest), one stopped short
///   (the sixth newest) and a bodyweight exercise (Pullups)
struct SampleHistory: Sendable {

    // MARK: - Properties
    static let defaultSeed: UInt64 = 2026

    let templates: [Workout]
    /// Oldest first.
    let sessions: [WorkoutSession]

    /// 12 weeks ending when it's first used, for previews and the mocked repositories.
    static let preview = SampleHistory()

    /// The catalog exercises the sample workouts use, each once, in workout order.
    static var exerciseDefinitions: [ExerciseDefinition] {
        var seen = Set<String>()
        return templates().flatMap(\.exercises).map(\.definition).filter { seen.insert($0.id).inserted }
    }

    // MARK: - Initializers
    /// The sample workouts and `weeks` of history from them, ending `now`.
    init(weeks: Int = 12, seed: UInt64 = defaultSeed, now: Date = .now, calendar: Calendar = .current) {
        templates = Self.templates(seed: seed)
        sessions = Self.sessions(from: templates, weeks: weeks, seed: seed, now: now, calendar: calendar)
    }

    // MARK: - Templates
    /// Push Day, Pull Day and Leg Day, made of `SampleExerciseCatalog` exercises. The IDs come
    /// from the seed, so adding them twice updates rather than duplicates them.
    static func templates(seed: UInt64 = defaultSeed) -> [Workout] {
        let catalog = SampleExerciseCatalog.self
        let push: [TemplateItem] = [
            TemplateItem(catalog.benchPress, sets: 4, reps: 5, rest: 150),
            TemplateItem(catalog.militaryPress, sets: 3, reps: 8, rest: 120),
            TemplateItem(catalog.inclineDumbbellPress, sets: 3, reps: 10, rest: 90),
            TemplateItem(catalog.sideLateralRaise, sets: 3, reps: 12, rest: 60),
            TemplateItem(catalog.tricepsPushdown, sets: 3, reps: 12, rest: 60)
        ]
        let pull: [TemplateItem] = [
            TemplateItem(catalog.pullups, sets: 4, reps: 8, rest: 120),
            TemplateItem(catalog.bentOverRow, sets: 4, reps: 8, rest: 120),
            TemplateItem(catalog.latPulldown, sets: 3, reps: 10, rest: 90),
            TemplateItem(catalog.facePull, sets: 3, reps: 15, rest: 60),
            TemplateItem(catalog.barbellCurl, sets: 3, reps: 10, rest: 60)
        ]
        let legs: [TemplateItem] = [
            TemplateItem(catalog.squat, sets: 4, reps: 5, rest: 180),
            TemplateItem(catalog.romanianDeadlift, sets: 3, reps: 8, rest: 150),
            TemplateItem(catalog.legPress, sets: 3, reps: 10, rest: 120),
            TemplateItem(catalog.lyingLegCurl, sets: 3, reps: 12, rest: 60),
            TemplateItem(catalog.calfRaise, sets: 3, reps: 12, rest: 60),
            TemplateItem(catalog.cableCrunch, sets: 3, reps: 12, rest: 60)
        ]

        var rng = SeededRandomNumberGenerator(seed: seed ^ 0x7E3A_7E5E_ED00)
        return [
            template(named: "Push Day", items: push, rng: &rng),
            template(named: "Pull Day", items: pull, rng: &rng),
            template(named: "Leg Day", items: legs, rng: &rng)
        ]
    }

    // MARK: - Sessions
    /// `weeks` of sessions from `templates` (workouts with no exercises are skipped), the last
    /// one ending today when today is a training day and there's time before `now`. Oldest first.
    static func sessions(
        from templates: [Workout],
        weeks: Int,
        seed: UInt64 = defaultSeed,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [WorkoutSession] {
        let templates = templates.filter { !$0.exercises.isEmpty }
        guard !templates.isEmpty, weeks > 0 else { return [] }

        var rng = SeededRandomNumberGenerator(seed: seed)
        let slots = schedule(weeks: weeks, templates: templates, now: now, calendar: calendar, rng: &rng)
        let stoppedShortIndex = slots.count >= 6 ? slots.count - 6 : nil
        let withoutHealthDataIndex = slots.count >= 3 ? slots.count - 3 : nil

        return slots.enumerated().compactMap { index, slot in
            let hasHealthData = index != withoutHealthDataIndex && !rng.chance(0.05)
            let session = session(
                for: slot,
                stoppedShort: index == stoppedShortIndex,
                hasHealthData: hasHealthData,
                calendar: calendar,
                rng: &rng
            )
            return endingBefore(now, session, calendar: calendar, rng: &rng)
        }
    }

    // MARK: - Streak
    /// Sessions from `templates` that make a streak of exactly `length` days, with its latest
    /// workout `daysAgo` days before `now`. Oldest first.
    ///
    /// Workouts are one to three days apart. Each ends on the day it counts for, today's by `now`.
    static func streakSessions(
        from templates: [Workout],
        length: Int,
        lastWorkoutDaysAgo daysAgo: Int,
        seed: UInt64 = defaultSeed,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [WorkoutSession] {
        let templates = templates.filter { !$0.exercises.isEmpty }
        guard !templates.isEmpty, length > 0, daysAgo >= 0 else { return [] }
        var rng = SeededRandomNumberGenerator(seed: seed)

        // Both ends of the streak are training days; the ones in between are up to chance.
        let firstDayAgo = daysAgo + length - 1
        var daysAgoToTrain = [daysAgo]
        while let earliest = daysAgoToTrain.last, earliest < firstDayAgo {
            daysAgoToTrain.append(min(firstDayAgo, earliest + Int.random(in: 1...3, using: &rng)))
        }

        return daysAgoToTrain.reversed().enumerated().compactMap { index, daysAgo in
            guard let date = calendar.date(byAdding: .day, value: -daysAgo, to: now),
                  let day = calendar.dateInterval(of: .day, for: date),
                  let start = startTime(on: day.start, calendar: calendar, rng: &rng) else {
                return nil
            }
            let slot = Slot(
                start: start,
                template: templates[index % templates.count],
                weeksAgo: max(0, now.timeIntervalSince(start)) / (7 * 86_400),
                isLighterWeek: false
            )
            var session = session(for: slot, stoppedShort: false, hasHealthData: true, calendar: calendar, rng: &rng)

            let latestEnd = min(now, day.end.addingTimeInterval(-60))
            if let end = session.endDate, end > latestEnd {
                let newStart = start.addingTimeInterval(latestEnd.timeIntervalSince(end))
                session.startDate = newStart
                session.endDate = latestEnd
                session.title = title(for: newStart, calendar: calendar)
            }
            return session
        }
    }

    // MARK: - Finished Workout
    /// A session of `template` ending at `end`, as if it had just come from the watch, with
    /// weights from each exercise's last session in `stats`.
    ///
    /// No set beats an earlier best, unless `withPR`: then the first set of the first exercise
    /// with an est. 1RM history goes one step past it. `prExercise` is that exercise, or `nil`
    /// when none had a history to beat.
    static func finishedSession(
        of template: Workout,
        stats: WorkoutStats,
        withPR: Bool,
        endingAt end: Date = .now,
        seed: UInt64 = UInt64(Date.now.timeIntervalSince1970 * 1000)
    ) -> (session: WorkoutSession, prExercise: ExerciseDefinition?) {
        var rng = SeededRandomNumberGenerator(seed: seed)
        var prExercise: ExerciseDefinition?

        let performed = template.exercises.map { exercise in
            let load = SampleLoad.load(for: exercise.definition)
            let history = stats.history(for: exercise.definition)
            let targetReps = max(1, exercise.setData.reps)
            let weight = history?.latestRecord.bestSet?.weight ?? load.weight(weeksAgo: 0)
            let best = history?.bestEstimatedOneRepMax

            // Stay at or under the best so far, so only the requested PR shows up.
            var reps = targetReps
            if let best, weight > 0 {
                reps = min(targetReps, Int((30 * (best / weight - 1) + 1e-6).rounded(.down)))
            }

            var sets = performedSets(
                for: exercise,
                weight: weight,
                reps: Array(repeating: max(1, reps), count: max(1, exercise.numberOfSets)),
                rng: &rng
            )

            if withPR, prExercise == nil, let best, weight > 0, OneRepMax.repRange.contains(targetReps), let first = sets.first {
                let personalRecord = setBeating(best, weight: weight, targetReps: targetReps, increment: load.increment)
                sets[0] = PerformedSet(
                    id: first.id,
                    set: first.set,
                    reps: personalRecord.reps,
                    weight: personalRecord.weight,
                    restTime: first.restTime
                )
                prExercise = exercise.definition
            }
            return PerformedExercise(id: rng.nextUUID(), exercise: exercise, sets: sets)
        }

        let duration = duration(of: performed, rng: &rng)
        let start = end.addingTimeInterval(-duration)
        let minutes = duration / 60
        let intensity = lowerBodyShare(of: template)
        let activeCalories = Int(minutes * (4.6 + 1.6 * intensity))

        let session = WorkoutSession(
            id: rng.nextUUID(),
            title: title(for: start, calendar: .current),
            workoutTemplate: template,
            performedExercises: performed,
            averageHeartRate: Int((120 + 14 * intensity).rounded()),
            duration: duration,
            startDate: start,
            endDate: end,
            totalCalories: activeCalories + Int(minutes * 1.25),
            activeCalories: activeCalories
        )
        return (session, prExercise)
    }
}

// MARK: - Templates
private extension SampleHistory {

    /// One exercise of a sample workout.
    struct TemplateItem {
        let definition: ExerciseDefinition
        let sets: Int
        let reps: Int
        let rest: TimeInterval

        init(_ definition: ExerciseDefinition, sets: Int, reps: Int, rest: TimeInterval) {
            self.definition = definition
            self.sets = sets
            self.reps = reps
            self.rest = rest
        }
    }

    static func template(named name: String, items: [TemplateItem], rng: inout SeededRandomNumberGenerator) -> Workout {
        let id = rng.nextUUID()
        var exercises: [Exercise] = []
        for item in items {
            exercises.append(Exercise(
                id: rng.nextUUID(),
                definition: item.definition,
                numberOfSets: item.sets,
                setData: ExerciseSet(id: rng.nextUUID(), reps: item.reps),
                restBetweenSets: item.rest
            ))
        }
        return Workout(id: id, name: name, exercises: exercises)
    }
}

// MARK: - Schedule
private extension SampleHistory {

    /// When a session happens and what it is, before its sets are made up.
    struct Slot {
        let start: Date
        let template: Workout
        /// How long before `now` it starts, in weeks; weights grow towards today.
        let weeksAgo: Double
        let isLighterWeek: Bool
    }

    /// Training days per week as offsets from the week's first day: three or four days.
    static let weekPatterns: [[Int]] = [
        [0, 2, 4], [1, 3, 5], [0, 2, 5],
        [0, 1, 3, 4], [0, 2, 4, 6], [1, 3, 4, 6]
    ]

    static func schedule(
        weeks: Int,
        templates: [Workout],
        now: Date,
        calendar: Calendar,
        rng: inout SeededRandomNumberGenerator
    ) -> [Slot] {
        guard let currentWeek = calendar.dateInterval(of: .weekOfYear, for: now) else { return [] }
        let todayOffset = calendar.dateComponents([.day], from: currentWeek.start, to: calendar.startOfDay(for: now)).day ?? 0
        // One week off, never this week or last week.
        let missedWeek = weeks >= 3 ? min(weeks - 1, max(2, weeks / 2 + Int.random(in: -1...1, using: &rng))) : nil

        var slots: [Slot] = []
        var templateIndex = 0

        for weeksAgo in stride(from: weeks - 1, through: 0, by: -1) {
            var days = weekPatterns.randomElement(using: &rng) ?? [0, 2, 4]
            guard weeksAgo != missedWeek,
                  let weekStart = calendar.date(byAdding: .weekOfYear, value: -weeksAgo, to: currentWeek.start) else {
                continue
            }

            if weeksAgo == 0 {
                // Train today when this week's plan still has a day to come, then stop at today.
                if !days.contains(todayOffset), let next = days.firstIndex(where: { $0 > todayOffset }) {
                    days[next] = todayOffset
                }
                days = days.filter { $0 <= todayOffset }
            }

            for dayOffset in days {
                guard let day = calendar.date(byAdding: .day, value: dayOffset, to: weekStart),
                      let start = startTime(on: day, calendar: calendar, rng: &rng) else {
                    continue
                }
                slots.append(Slot(
                    start: start,
                    template: templates[templateIndex % templates.count],
                    weeksAgo: now.timeIntervalSince(start) / (7 * 86_400),
                    isLighterWeek: weeksAgo % 7 == 3
                ))
                templateIndex += 1
            }
        }
        return slots
    }

    /// Morning (06:15–07:45), lunchtime (12:00–13:00) or evening (17:15–20:15).
    static func startTime(on day: Date, calendar: Calendar, rng: inout SeededRandomNumberGenerator) -> Date? {
        let roll = Double.random(in: 0..<1, using: &rng)
        let minutes = switch roll {
        case ..<0.3: Int.random(in: 375...465, using: &rng)
        case ..<0.45: Int.random(in: 720...780, using: &rng)
        default: Int.random(in: 1035...1215, using: &rng)
        }
        return calendar.date(
            bySettingHour: minutes / 60,
            minute: minutes % 60,
            second: Int.random(in: 0...59, using: &rng),
            of: day
        )
    }

    /// Today's session moved earlier when it would end after `now`, or dropped when that would
    /// put it before 05:00.
    static func endingBefore(
        _ now: Date,
        _ session: WorkoutSession,
        calendar: Calendar,
        rng: inout SeededRandomNumberGenerator
    ) -> WorkoutSession? {
        guard let end = session.endDate, end > now, let duration = session.duration else { return session }

        let newEnd = now.addingTimeInterval(-TimeInterval.random(in: 600...2400, using: &rng))
        let newStart = newEnd.addingTimeInterval(-duration)
        guard let earliest = calendar.date(bySettingHour: 5, minute: 0, second: 0, of: now), newStart >= earliest else {
            return nil
        }

        var moved = session
        moved.startDate = newStart
        moved.endDate = newEnd
        moved.title = title(for: newStart, calendar: calendar)
        return moved
    }
}

// MARK: - Session Building
private extension SampleHistory {

    static func session(
        for slot: Slot,
        stoppedShort: Bool,
        hasHealthData: Bool,
        calendar: Calendar,
        rng: inout SeededRandomNumberGenerator
    ) -> WorkoutSession {
        // A good day adds a rep to every set, which is where most PRs come from.
        let isGoodDay = !slot.isLighterWeek && rng.chance(0.12)
        var setsLeft = stoppedShort ? max(1, Int(Double(slot.template.totalSets) * 0.55)) : .max
        var performed: [PerformedExercise] = []

        for exercise in slot.template.exercises where setsLeft > 0 {
            let load = SampleLoad.load(for: exercise.definition)
            var weight = load.weight(weeksAgo: slot.weeksAgo)
            if slot.isLighterWeek, !load.isBodyweight {
                weight = load.rounded(weight * 0.85)
            }
            // Bodyweight exercises gain a rep every ten weeks instead of weight.
            let targetReps = max(1, exercise.setData.reps)
            let baseReps = load.isBodyweight ? max(3, targetReps - Int(slot.weeksAgo / 10)) : targetReps
            let setCount = min(max(1, exercise.numberOfSets), setsLeft)

            // Fatigue: later sets sometimes lose a rep, the last one more often.
            let reps = (0..<setCount).map { index in
                var reps = baseReps + (isGoodDay ? 1 : 0)
                if index > 0, rng.chance(0.15 * Double(index)) { reps -= 1 }
                if index == setCount - 1, rng.chance(0.25) { reps -= 1 }
                return max(1, reps)
            }
            let sets = performedSets(for: exercise, weight: weight, reps: reps, rng: &rng)
            setsLeft -= sets.count
            performed.append(PerformedExercise(id: rng.nextUUID(), exercise: exercise, sets: sets))
        }

        let duration = duration(of: performed, rng: &rng)
        let minutes = duration / 60
        let intensity = lowerBodyShare(of: slot.template)

        let averageHeartRate = hasHealthData
            ? Int((118 + 14 * intensity + Double.random(in: -6...6, using: &rng)).rounded())
            : nil
        let activeCalories = hasHealthData
            ? Int(minutes * (4.6 + 1.6 * intensity + Double.random(in: -0.4...0.4, using: &rng)))
            : nil

        return WorkoutSession(
            id: rng.nextUUID(),
            title: title(for: slot.start, calendar: calendar),
            workoutTemplate: slot.template,
            performedExercises: performed,
            averageHeartRate: averageHeartRate,
            duration: duration,
            startDate: slot.start,
            endDate: slot.start.addingTimeInterval(duration),
            totalCalories: activeCalories.map { $0 + Int(minutes * 1.25) },
            activeCalories: activeCalories
        )
    }

    /// One set of `exercise` per entry in `reps`, all at `weight`. Rest follows every set but
    /// the last, as the watch records it.
    static func performedSets(
        for exercise: Exercise,
        weight: Double,
        reps: [Int],
        rng: inout SeededRandomNumberGenerator
    ) -> [PerformedSet] {
        let lastIndex = reps.count - 1
        return reps.enumerated().map { index, repCount in
            let restTime = index == lastIndex
                ? 0
                : max(30, (exercise.restBetweenSets + TimeInterval.random(in: -10...40, using: &rng)).rounded())
            return PerformedSet(id: rng.nextUUID(), set: exercise.setData, reps: repCount, weight: weight, restTime: restTime)
        }
    }

    /// Warm-up, 35–60 s per set, the rests, a move between exercises and a cool-down.
    static func duration(of performed: [PerformedExercise], rng: inout SeededRandomNumberGenerator) -> TimeInterval {
        var duration = TimeInterval.random(in: 300...540, using: &rng)
        for (index, exercise) in performed.enumerated() {
            if index > 0 {
                duration += TimeInterval.random(in: 60...150, using: &rng)
            }
            for set in exercise.sets {
                duration += TimeInterval.random(in: 35...60, using: &rng) + set.restTime
            }
        }
        duration += TimeInterval.random(in: 60...240, using: &rng)
        return duration.rounded()
    }

    /// The share of a workout's sets that train legs, 0–1: leg days run hotter.
    static func lowerBodyShare(of template: Workout) -> Double {
        let total = template.totalSets
        guard total > 0 else { return 0 }
        let legs = template.exercises
            .filter { $0.definition.primaryMuscleGroupCategories.contains(.legs) }
            .reduce(0) { $0 + $1.numberOfSets }
        return Double(legs) / Double(total)
    }

    /// The lightest set that beats `best`: one more rep first (up to 12), then the next weight up.
    static func setBeating(_ best: Double, weight: Double, targetReps: Int, increment: Double) -> (weight: Double, reps: Int) {
        var candidate = (weight: weight, reps: targetReps)
        let maxReps = min(OneRepMax.repRange.upperBound, targetReps + 1)
        while (OneRepMax.estimate(weight: candidate.weight, reps: candidate.reps) ?? 0) <= best + 0.01 {
            if candidate.reps < maxReps {
                candidate.reps += 1
            } else {
                candidate = (candidate.weight + increment, targetReps)
            }
        }
        return candidate
    }

    /// The title the watch gives a session, e.g. "Dec 08, 18:40".
    static func title(for start: Date, calendar: Calendar) -> String {
        start.formatted(
            .verbatim(
                "\(month: .abbreviated) \(day: .twoDigits), \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)",
                locale: .current,
                timeZone: calendar.timeZone,
                calendar: calendar
            )
        )
    }
}
