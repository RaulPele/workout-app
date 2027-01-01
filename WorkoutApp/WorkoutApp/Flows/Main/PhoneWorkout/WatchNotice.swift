//
//  WatchNotice.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - WatchNotice
/// What the screen says when the Watch didn't do what was asked from this iPhone.
struct WatchNotice: Equatable {

    // MARK: - Properties
    let title: String
    let message: String

    // MARK: - Initializers
    /// `nil` while there's nothing to say: the Watch still has time to answer, or nothing was asked.
    init?(state: WatchRequestState?) {
        switch state {
        case .noAnswer(let action):
            title = "Your Watch didn’t answer"
            message = Self.noAnswerMessage(for: action)
        case .declined(let action):
            title = "Your workout has changed"
            message = Self.declinedMessage(for: action)
        case .sending, nil:
            return nil
        }
    }

    // MARK: - Private Methods
    private static func noAnswerMessage(for action: LiveWorkoutRequest.Action) -> String {
        switch action {
        case .logSet: "This set isn’t logged yet. Your numbers are still here."
        case .skipRest: "The rest carries on."
        case .swapExercise: "The exercise is still the same."
        case .pause: "The workout isn’t paused."
        case .resume: "The workout is still paused."
        case .end: "The workout carries on."
        case .discard: "Nothing was discarded. The workout carries on."
        case .addExercises(let exercises):
            exercises.count == 1 ? "The exercise isn’t added yet." : "The exercises aren’t added yet."
        case .moveToNextExercise, .switchExercise: "You’re still on the same exercise."
        case .removeExercise: "The exercise is still there."
        case .setRestTime: "The rest time is still the same."
        }
    }

    private static func declinedMessage(for action: LiveWorkoutRequest.Action) -> String {
        switch action {
        case .logSet: "The set wasn’t logged."
        case .discard: "It has more sets now, so nothing was discarded."
        case .removeExercise: "The exercise has sets now, so it stays."
        case .skipRest, .swapExercise, .pause, .resume, .end,
             .addExercises, .moveToNextExercise, .switchExercise, .setRestTime: "Check it and try again."
        }
    }
}
