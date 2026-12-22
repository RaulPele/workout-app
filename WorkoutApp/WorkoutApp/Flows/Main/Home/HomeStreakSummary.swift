//
//  HomeStreakSummary.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - HomeStreakSummary
/// What Home's streak card says: the streak, how hot it burns and what keeps it lit, or that the
/// fire burned down. From `WorkoutStats.trainingStreak()` and `streakHeat()`.
struct HomeStreakSummary: Equatable {

    // MARK: - Properties
    /// "12-day streak", "The fire burned down".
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
            title = "The fire burned down"
            message = "\(days.formatted()) days without a workout. One workout lights it again."
        } else {
            // Sessions, but none with a logged set.
            isLit = false
            title = "The fire isn't lit yet"
            message = "A workout with at least one logged set lights it."
        }
    }

    // MARK: - Private Methods
    /// A streak only gets down to embers by cooling: a new one starts out warm.
    private static func flameText(for band: HeatBand) -> String {
        switch band {
        case .embers: "Down to embers."
        case .warm: "Glowing warm."
        case .gold: "Burning gold."
        case .whiteHot: "Burning white-hot."
        case .blue: "Blue flame. This is as hot as it gets."
        }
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
