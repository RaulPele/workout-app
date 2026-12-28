//
//  EndWorkoutQuestion.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - EndWorkoutQuestion
/// What End asks about when a workout is empty or very short: keep it, or throw it away?
struct EndWorkoutQuestion: Identifiable, Equatable {

    // MARK: - Answer
    enum Answer {
        case save
        case discard
    }

    // MARK: - Properties
    /// A workout shorter than this asks whether to save it, even with sets logged.
    static let shortWorkoutLimit: TimeInterval = 2 * 60

    let id = UUID()
    let loggedSetCount: Int
    let elapsedTime: TimeInterval

    /// What discarding would lose, such as "1 set in 1:12".
    var summary: String {
        "\(setsText) in \(Duration.seconds(elapsedTime.rounded(.down)).formatted(.time(pattern: .minuteSecond)))"
    }

    /// The same as VoiceOver should say it: "1 set in 1 minute, 12 seconds".
    var spokenSummary: String {
        "\(setsText) in \(elapsedTime.spokenDuration)"
    }

    // MARK: - Public Methods
    /// The question to ask before ending, or `nil` when there's enough in the workout to just save it.
    static func ifNeeded(loggedSetCount: Int, elapsedTime: TimeInterval) -> EndWorkoutQuestion? {
        guard loggedSetCount == 0 || elapsedTime < shortWorkoutLimit else { return nil }
        return EndWorkoutQuestion(loggedSetCount: loggedSetCount, elapsedTime: elapsedTime)
    }

    // MARK: - Private Properties
    private var setsText: String {
        switch loggedSetCount {
        case 0: "No sets"
        case 1: "1 set"
        default: "\(loggedSetCount) sets"
        }
    }
}
