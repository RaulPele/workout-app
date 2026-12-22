//
//  TrainingStreak.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - TrainingStreak
/// The streak rule, worked out from the dates of the workouts that count.
///
/// Rest days are part of training, so up to `maxRestDays` of them in a row keep a streak alive.
/// Train on day 0 and the next workout can come on day 4 at the latest; when day 4 passes without
/// one, the streak is over. Its length is the calendar days from its first workout to its latest,
/// both included, so only a workout moves the number: it doesn't grow on a rest day.
///
/// Foundation only and free of the app's models, so the Watch can compile this file too.
struct TrainingStreak: Equatable, Sendable {

    // MARK: - Run
    /// Training days with at most `maxRestDays` rest days between one and the next.
    struct Run: Equatable, Sendable {
        /// The start of the first training day.
        let firstDay: Date
        /// The start of the latest training day.
        let lastDay: Date
        /// Calendar days from the first to the latest, both included.
        let length: Int

        // MARK: - Initializers
        /// A run of one training day.
        init(day: Date) {
            self.init(firstDay: day, lastDay: day, length: 1)
        }

        private init(firstDay: Date, lastDay: Date, length: Int) {
            self.firstDay = firstDay
            self.lastDay = lastDay
            self.length = length
        }

        // MARK: - Public Methods
        /// This run with a workout on `day`, or `nil` when more than `maxRestDays` rest days in
        /// between ended it. `day` is the start of a day, no earlier than `lastDay`.
        func extended(to day: Date, calendar: Calendar) -> Run? {
            let gap = calendar.dayCount(from: lastDay, to: day)
            guard gap <= TrainingStreak.maxRestDays + 1 else { return nil }
            return Run(firstDay: firstDay, lastDay: day, length: length + gap)
        }
    }

    // MARK: - Properties
    /// The most rest days in a row that keep a streak alive.
    static let maxRestDays = 3

    /// The streak that a workout can still extend, or `nil` when it ended or never began.
    let current: Run?
    /// The longest ever, the current one included. The earlier one when two are as long.
    let longest: Run?
    /// The start of the latest training day, whether or not its streak is still alive.
    let lastTrainingDay: Date?
    /// The start of the last day a workout still keeps `current` alive; `nil` without one.
    let lastDayToTrain: Date?
    /// Calendar days since the latest training day: 0 when it's today. `nil` with no workouts.
    let daysSinceTraining: Int?

    // MARK: - Computed Properties
    var isDoneToday: Bool {
        daysSinceTraining == 0
    }

    /// Today is the last day to train.
    var isLastDay: Bool {
        current != nil && daysSinceTraining == Self.maxRestDays + 1
    }

    /// Whole days that passed without a workout, today not included: 4 on the day after the last
    /// day to train. `nil` with no workouts.
    var daysWithoutTraining: Int? {
        daysSinceTraining.map { max(0, $0 - 1) }
    }

    // MARK: - Initializers
    /// - Parameters:
    ///   - trainingDates: a moment in each workout that counts, in any order. Several on one day
    ///     count once, and days after today are left out.
    ///   - now: decides what today is.
    init(trainingDates: some Sequence<Date>, now: Date, calendar: Calendar) {
        let today = calendar.startOfDay(for: now)
        let days = Set(trainingDates.map { calendar.startOfDay(for: $0) })
            .filter { $0 <= today }
            .sorted()

        guard let firstDay = days.first, let lastDay = days.last else {
            current = nil
            longest = nil
            lastTrainingDay = nil
            lastDayToTrain = nil
            daysSinceTraining = nil
            return
        }

        let maxGap = Self.maxRestDays + 1
        var runs = [Run(day: firstDay)]
        for day in days.dropFirst() {
            if let longer = runs[runs.count - 1].extended(to: day, calendar: calendar) {
                runs[runs.count - 1] = longer
            } else {
                runs.append(Run(day: day))
            }
        }

        let daysSinceTraining = calendar.dayCount(from: lastDay, to: today)
        let isAlive = daysSinceTraining <= maxGap
        self.daysSinceTraining = daysSinceTraining
        lastTrainingDay = lastDay
        current = isAlive ? runs.last : nil
        lastDayToTrain = isAlive ? calendar.day(maxGap, after: lastDay) : nil
        longest = runs.dropFirst().reduce(runs.first) { longest, run in
            run.length > (longest?.length ?? 0) ? run : longest
        }
    }
}

// MARK: - Calendar
/// Whole calendar days between starts of days. A day can start at 1:00 where the clocks change at
/// midnight, and counting from there to the next midnight comes out a day short, so these aim for
/// the middle of the later day.
private extension Calendar {

    func dayCount(from start: Date, to end: Date) -> Int {
        dateComponents([.day], from: start, to: middle(ofDayStarting: end)).day ?? 0
    }

    /// The start of the day `count` days after the one starting at `start`.
    func day(_ count: Int, after start: Date) -> Date? {
        date(byAdding: .day, value: count, to: middle(ofDayStarting: start)).map { startOfDay(for: $0) }
    }

    /// Between 11:00 and 13:00, whatever the clocks do that day.
    func middle(ofDayStarting start: Date) -> Date {
        start.addingTimeInterval(12 * 3600)
    }
}
