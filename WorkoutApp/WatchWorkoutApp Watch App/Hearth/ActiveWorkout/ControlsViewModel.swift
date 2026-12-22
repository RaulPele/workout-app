//
//  ControlsViewModel.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - ControlsViewModel
/// The Controls page: the workout's name and time, Pause, and End with the question it may ask first.
@MainActor @Observable
final class ControlsViewModel {

    // MARK: - Properties
    /// A workout shorter than this asks whether to save it, even with sets logged.
    static let shortWorkoutLimit: TimeInterval = 2 * 60

    /// Shown while it isn't `nil`.
    var endQuestion: EndWorkoutQuestion?
    @ObservationIgnored private var endAnswer: EndWorkoutQuestion.Answer?
    private let workoutManager: WorkoutManager

    // MARK: - Computed Properties
    var workoutName: String {
        workoutManager.progress?.template.name ?? ""
    }

    var isRunning: Bool {
        workoutManager.running
    }

    var isInProgress: Bool {
        workoutManager.lifecycle.isInProgress
    }

    var startDate: Date {
        workoutManager.workoutStartDate ?? .now
    }

    // MARK: - Initializers
    init(workoutManager: WorkoutManager) {
        self.workoutManager = workoutManager
    }

    // MARK: - Public Methods
    func elapsedTime(at date: Date) -> TimeInterval {
        workoutManager.elapsedTime(at: date)
    }

    func togglePause() {
        workoutManager.togglePauseWorkout()
    }

    /// Ends and saves the workout, or asks first when there's little or nothing in it.
    func end() {
        guard isInProgress else { return }
        let loggedSetCount = workoutManager.progress?.loggedSetCount ?? 0
        let elapsedTime = workoutManager.elapsedTime(at: .now)

        if loggedSetCount == 0 || elapsedTime < Self.shortWorkoutLimit {
            endQuestion = EndWorkoutQuestion(loggedSetCount: loggedSetCount, elapsedTime: elapsedTime)
        } else {
            workoutManager.endWorkout()
        }
    }

    /// Queues the answer and closes the question. `endQuestionDidDismiss()` acts on it, so the summary
    /// sheet never presents while this one is still closing.
    func answerEndQuestion(_ answer: EndWorkoutQuestion.Answer) {
        endAnswer = answer
        endQuestion = nil
    }

    /// Without an answer the question was closed, and the workout carries on.
    func endQuestionDidDismiss() {
        guard let endAnswer else { return }
        self.endAnswer = nil

        switch endAnswer {
        case .save:
            workoutManager.endWorkout()
        case .discard:
            workoutManager.discardActiveWorkout()
        }
    }
}
