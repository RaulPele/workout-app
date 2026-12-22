//
//  HomeStreakSummary.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - HomeStreakSummary
/// What Home's streak card says: the streak, how hot it burns and what keeps it lit, or that the
/// dragon dozed off. From `WorkoutStats.trainingStreak()` and `streakHeat()`.
struct HomeStreakSummary: Equatable {

    // MARK: - Properties
    /// "12-day streak", "Your dragon dozed off".
    let title: String
    /// "Burning gold. Train by Thursday to keep it lit."
    let message: String
    let heat: StreakHeat
    /// There's a streak a workout can still extend.
    let isLit: Bool

    // MARK: - Computed Properties
    /// "Gold · 66".
    var heatText: String {
        "\(heat.band.title) · \(heat.value)"
    }

    /// "12-day streak. Burning gold. Done for today."
    var accessibilityLabel: String {
        "\(title). \(message)"
    }

    /// "Heart heat 66 of 100, gold".
    var accessibilityValue: String {
        "Heart heat \(heat.value) of 100, \(heat.band.title.lowercased())"
    }

    // MARK: - Initializers
    init(streak: TrainingStreak, heat: StreakHeat, calendar: Calendar) {
        self.heat = heat

        if let current = streak.current {
            isLit = true
            title = "\(current.length.formatted())-day streak"
            message = "\(Self.flameText(for: heat.band)) \(Self.nextStepText(for: streak, calendar: calendar))"
        } else if let days = streak.daysWithoutTraining {
            isLit = false
            title = "Your dragon dozed off"
            message = "\(days.formatted()) days without a workout. One workout wakes him up."
        } else {
            // Sessions, but none with a logged set.
            isLit = false
            title = "Your dragon hasn't hatched"
            message = "A workout with at least one logged set hatches him."
        }
    }

    // MARK: - Private Methods
    /// "Burning gold."
    private static func flameText(for band: HeatBand) -> String {
        band == .blue ? "\(band.flameText). This is as hot as it gets." : "\(band.flameText)."
    }

    private static func nextStepText(for streak: TrainingStreak, calendar: Calendar) -> String {
        if streak.isDoneToday {
            return "Done for today."
        }
        guard !streak.isLastDay, let lastDay = streak.lastDayToTrain else {
            return "Train today to keep it lit."
        }
        let weekday = lastDay.formatted(Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).weekday(.wide))
        return "Train by \(weekday) to keep it lit."
    }
}
