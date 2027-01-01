//
//  PhoneWorkoutPresenter.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation
import Observation

// MARK: - PhoneWorkoutPresenter
/// Starts workouts, on the Watch when there is one and on this iPhone otherwise, and opens and minimises the one
/// that's running. The tabs' screens share it. Also asks about one the app closed on.
@MainActor
@Observable
final class PhoneWorkoutPresenter {

    // MARK: - PendingStart
    /// A workout someone asked to start.
    private struct PendingStart {
        let template: Workout
        let isFreestyle: Bool
    }

    // MARK: - WatchState
    struct WatchState: Equatable {
        let lifecycle: WorkoutLifecycle
        let startDate: Date?
        let isConnected: Bool
    }

    // MARK: - Properties
    /// What's up, full screen.
    var presented: PhoneWorkoutScreen?
    /// The workout that's running on this iPhone, on screen or in the bar above the tabs.
    private var phoneWorkout: PhoneWorkoutViewModel?
    /// The one that's running on the Watch.
    private var watchWorkout: PhoneWorkoutViewModel?
    @ObservationIgnored private var watchWorkoutStart: Date?

    /// Shown while it isn't `nil`.
    var unfinishedQuestion: UnfinishedWorkoutQuestion?
    /// "Not now" holds until the next launch, or until another workout is started.
    private var hasAskedAboutUnfinished = false
    @ObservationIgnored private var unfinishedAnswer: UnfinishedWorkoutQuestion.Answer?
    /// What brought up the question. It starts once the unfinished one is discarded.
    @ObservationIgnored private var pendingStart: PendingStart?

    @ObservationIgnored private let workout: any LiveWorkout
    @ObservationIgnored private let watch: any LiveWorkout
    @ObservationIgnored private let watchStarter: any WatchWorkoutStarting
    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol

    // MARK: - Computed Properties
    /// What the bar above the tabs is about. This iPhone's own comes first, because nothing else can end that one.
    var current: PhoneWorkoutViewModel? {
        phoneWorkout ?? watchWorkout
    }

    /// There's one at a time, so nothing offers to start another meanwhile. One on a Watch that's out of reach
    /// doesn't count: it may never come back.
    var hasWorkout: Bool {
        phoneWorkout != nil || watchWorkout.map { $0.lostSince == nil } ?? false
    }

    /// Whether a workout started now goes to the Watch.
    var startsOnWatch: Bool {
        watchStarter.isAvailable
    }

    var lifecycle: WorkoutLifecycle {
        workout.lifecycle
    }

    /// Changes when the Watch starts, ends or goes on to another workout, and when it's lost or back.
    var watchState: WatchState {
        WatchState(
            lifecycle: watch.lifecycle,
            startDate: watch.progress?.startDate,
            isConnected: watch.watchConnection == .connected
        )
    }

    private var presentedWorkout: PhoneWorkoutViewModel? {
        guard case .workout(let viewModel) = presented else { return nil }
        return viewModel
    }

    var needsToAskAboutUnfinished: Bool {
        workout.interruptedProgress != nil && !hasAskedAboutUnfinished
    }

    // MARK: - Initializers
    init(
        workout: any LiveWorkout,
        watch: any LiveWorkout,
        watchStarter: any WatchWorkoutStarting,
        statsService: any WorkoutStatsServiceProtocol
    ) {
        self.workout = workout
        self.watch = watch
        self.watchStarter = watchStarter
        self.statsService = statsService
    }

    // MARK: - Public Methods
    /// Starts the workout and opens it, or opens the one that's running already. An unfinished one on this iPhone
    /// is asked about first, because starting here overwrites it.
    func start(_ template: Workout) {
        start(PendingStart(template: template, isFreestyle: false))
    }

    /// The same for a workout with nothing planned.
    func startFreestyle() {
        start(PendingStart(template: .freestyle(), isFreestyle: true))
    }

    func open() {
        presented = current.map(PhoneWorkoutScreen.workout)
    }

    /// Call whenever `lifecycle` changes, and when the tabs appear.
    /// - Parameter canOpen: Nothing else is open, which would keep the full screen from showing.
    func lifecycleDidChange(canOpen: Bool) {
        switch workout.lifecycle {
        case .finished, .idle:
            // Closing the full screen first keeps the workout on it while it slides away.
            if let presentedWorkout, presentedWorkout === phoneWorkout {
                self.presented = nil
            } else {
                putAway()
            }
        case .starting, .failedToStart, .active, .saving, .saveFailed:
            if pickUpWorkout(), canOpen {
                open()
            }
        }
    }

    /// Call whenever `watchState` changes, and when the tabs appear. The Watch's workout only shows in the bar,
    /// because it was started there, except when this iPhone waits for it. That can also be another one than it
    /// asked for, which was running there already.
    func watchStateDidChange() {
        guard watch.lifecycle == .active, let progress = watch.progress else {
            // As above, closing the full screen first.
            if let presentedWorkout, presentedWorkout === watchWorkout {
                self.presented = nil
            } else {
                putAwayWatchWorkout()
            }
            return
        }
        if watchWorkout == nil || watchWorkoutStart != progress.startDate {
            takeOnWatchWorkout(progress)
        }
        if case .watchStart(let viewModel) = presented, watchState.isConnected, let watchWorkout {
            viewModel.watchDidAnswer()
            presented = .workout(watchWorkout)
        }
    }

    private func takeOnWatchWorkout(_ progress: WorkoutProgress) {
        let isOpen = presentedWorkout != nil && presentedWorkout === watchWorkout
        let viewModel = makeViewModel(workout: watch, template: progress.template, isFreestyle: progress.isFreestyle)
        watchWorkout = viewModel
        watchWorkoutStart = progress.startDate
        if isOpen {
            presented = .workout(viewModel)
        }
    }

    func handleDoneTapped() {
        presented = nil
    }

    /// Minimised, or the workout is over.
    func presentedDidClose() {
        if watch.lifecycle == .finished {
            putAwayWatchWorkout()
        }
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
            beginHere(PendingStart(template: progress.template, isFreestyle: progress.isFreestyle))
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
            if hasWorkout {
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
        if startsOnWatch {
            beginOnWatch(start)
        } else {
            beginHere(start)
        }
    }

    private func beginOnWatch(_ start: PendingStart) {
        let viewModel = WatchStartViewModel(
            workout: start.template,
            isFreestyle: start.isFreestyle,
            starter: watchStarter,
            onCancel: { [weak self] in
                self?.presented = nil
            },
            onStartHere: { [weak self] in
                self?.beginHere(start)
            }
        )
        presented = .watchStart(viewModel)
        viewModel.start()
    }

    private func beginHere(_ start: PendingStart) {
        phoneWorkout = makeViewModel(workout: workout, template: start.template, isFreestyle: start.isFreestyle)
        open()
        Task { await workout.startWorkout(template: start.template, isFreestyle: start.isFreestyle) }
    }

    /// Takes on a workout that wasn't started here: recovered after a crash, or still running from before the
    /// tabs went away, as they do when the user signs out. Returns whether there was one.
    @discardableResult
    private func pickUpWorkout() -> Bool {
        guard phoneWorkout == nil, let progress = workout.progress else { return false }
        phoneWorkout = makeViewModel(workout: workout, template: progress.template, isFreestyle: progress.isFreestyle)
        return true
    }

    private func putAway() {
        workout.dismissSummary()
        phoneWorkout = nil
    }

    private func putAwayWatchWorkout() {
        watch.dismissSummary()
        watchWorkout = nil
        watchWorkoutStart = nil
    }

    private func makeViewModel(
        workout: any LiveWorkout,
        template: Workout,
        isFreestyle: Bool
    ) -> PhoneWorkoutViewModel {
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
