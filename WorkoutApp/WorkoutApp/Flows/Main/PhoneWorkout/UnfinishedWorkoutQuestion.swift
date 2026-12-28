//
//  UnfinishedWorkoutQuestion.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - UnfinishedWorkoutQuestion
/// Asked about a workout the app closed on that can't simply carry on: resume it, or throw it away?
struct UnfinishedWorkoutQuestion: Identifiable, Equatable {

    // MARK: - Answer
    enum Answer {
        case resume
        case discard
    }

    // MARK: - Properties
    let id = UUID()
    let progress: WorkoutProgress

    /// "Push Day has 7 logged sets."
    var message: String {
        "\(progress.template.name) has \(loggedSetsText)."
    }

    /// "This deletes 7 logged sets for good."
    var discardMessage: String {
        "This deletes \(loggedSetsText) for good."
    }

    // MARK: - Private Properties
    private var loggedSetsText: String {
        "\(progress.loggedSetCount) logged \(progress.loggedSetCount == 1 ? "set" : "sets")"
    }
}
