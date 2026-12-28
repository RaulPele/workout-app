//
//  PhoneWorkoutPresenter.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation
import Observation

// MARK: - PhoneWorkoutPresenter
/// Starts workouts on the iPhone, and opens and minimises the one that's running. The tabs' screens share it.
/// Also asks about one the app closed on.
@MainActor
@Observable
final class PhoneWorkoutPresenter {

    // MARK: - PendingStart
    /// A workout someone asked to start.
    private struct PendingStart {
        let template: Workout
        let isFreestyle: Bool
    }

    // MARK: - Properties
    /// The workout that's up, full screen.
    var presented: PhoneWorkoutViewModel?
    /// The workout that's running, on screen or in the bar above the tabs.
    private(set) var current: PhoneWorkoutViewModel?

    /// Shown while it isn't `nil`.
    var unfinishedQuestion: UnfinishedWorkoutQuestion?
    /// "Not now" holds until the next launch, or until another workout is started.
    private var hasAskedAboutUnfinished = false
    @ObservationIgnored private var unfinishedAnswer: UnfinishedWorkoutQuestion.Answer?
    /// What brought up the question. It starts once the unfinished one is discarded.
    @ObservationIgnored private var pendingStart: PendingStart?

    @ObservationIgnored private let workout: any LiveWorkout
    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol

    // MARK: - Computed Properties
    /// There's one at a time, so nothing offers to start another meanwhile.
    var hasWorkout: Bool {
        current != nil
    }

    var lifecycle: WorkoutLifecycle {
        workout.lifecycle
    }

    var needsToAskAboutUnfinished: Bool {
        workout.interruptedProgress != nil && !hasAskedAboutUnfinished
    }

    // MARK: - Initializers
    init(workout: any LiveWorkout, statsService: any WorkoutStatsServiceProtocol) {
        self.workout = workout
        self.statsService = statsService
    }

    // MARK: - Public Methods
    /// Starts the workout and opens it. An unfinished one is asked about first, because starting overwrites it.
    func start(_ template: Workout) {
        start(PendingStart(template: template, isFreestyle: false))
    }

    /// The same for a workout with nothing planned.
    func startFreestyle() {
        start(PendingStart(template: .freestyle(), isFreestyle: true))
    }

    func open() {
        presented = current
    }

    /// Call whenever `lifecycle` changes, and when the tabs appear.
    /// - Parameter canOpen: Nothing else is open, which would keep the full screen from showing.
    func lifecycleDidChange(canOpen: Bool) {
        switch workout.lifecycle {
        case .finished, .idle:
            // Closing the full screen first keeps the workout on it while it slides away.
            if presented == nil {
                putAway()
            } else {
                presented = nil
            }
        case .starting, .failedToStart, .active, .saving, .saveFailed:
            if pickUpWorkout(), canOpen {
                open()
            }
        }
    }

    func handleDoneTapped() {
        presented = nil
    }

    /// Minimised, or the workout is over.
    func presentedDidClose() {
        switch workout.lifecycle {
        case .finished, .saveFailed, .idle:
            putAway()
        case .starting, .failedToStart, .active, .saving:
            break
        }
    }

    // MARK: - Unfinished workout
    func askAboutUnfinished() {
        guard let progress = workout.interruptedProgress else { return }
        hasAskedAboutUnfinished = true
        unfinishedQuestion = UnfinishedWorkoutQuestion(progress: progress)
    }

    /// Closes the question. `unfinishedQuestionDidClose()` acts on the answer, so the full screen never opens
    /// while the question is still up.
    func handleUnfinishedAnswer(_ answer: UnfinishedWorkoutQuestion.Answer) {
        unfinishedAnswer = answer
        unfinishedQuestion = nil
    }

    /// Without an answer it was closed, which means "not now": the sets are kept, and nothing starts.
    func unfinishedQuestionDidClose() {
        let answer = unfinishedAnswer
        let start = pendingStart
        unfinishedAnswer = nil
        pendingStart = nil

        switch answer {
        case .resume:
            guard let progress = workout.interruptedProgress else { return }
            workout.resumeInterruptedWorkout(progress)
            begin(PendingStart(template: progress.template, isFreestyle: progress.isFreestyle))
        case .discard:
            workout.discardUnfinishedWorkout()
            if let start {
                begin(start)
            }
        case nil:
            break
        }
    }

    // MARK: - Private Methods
    private func start(_ start: PendingStart) {
        Task {
            await workout.waitForRecovery()
            pickUpWorkout()
            if current != nil {
                open()
            } else if workout.interruptedProgress != nil {
                pendingStart = start
                askAboutUnfinished()
            } else {
                begin(start)
            }
        }
    }

    private func begin(_ start: PendingStart) {
        current = makeViewModel(template: start.template, isFreestyle: start.isFreestyle)
        open()
        Task { await workout.startWorkout(template: start.template, isFreestyle: start.isFreestyle) }
    }

    /// Takes on a workout that wasn't started here: recovered after a crash, or still running from before the
    /// tabs went away, as they do when the user signs out. Returns whether there was one.
    @discardableResult
    private func pickUpWorkout() -> Bool {
        guard current == nil, let progress = workout.progress else { return false }
        current = makeViewModel(template: progress.template, isFreestyle: progress.isFreestyle)
        return true
    }

    private func putAway() {
        workout.dismissSummary()
        current = nil
    }

    private func makeViewModel(template: Workout, isFreestyle: Bool) -> PhoneWorkoutViewModel {
        PhoneWorkoutViewModel(
            workout: workout,
            template: template,
            isFreestyle: isFreestyle,
            statsService: statsService
        ) { [weak self] in
            self?.presented = nil
        }
    }
}
