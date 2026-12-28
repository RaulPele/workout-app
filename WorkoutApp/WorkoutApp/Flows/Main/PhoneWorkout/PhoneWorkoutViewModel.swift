//
//  PhoneWorkoutViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - PhoneWorkoutViewModel
/// A workout running on the iPhone, for its full screen and for the bar above the tabs. The workout itself
/// lives in `LiveWorkout`; this holds what's on screen: the numbers about to be logged, and what's open.
///
/// It outlives the full screen, so a weight typed before minimising is still there afterwards.
@MainActor
@Observable
final class PhoneWorkoutViewModel: Identifiable {

    // MARK: - Screen
    enum Screen: Equatable {
        case workout
        case saving
        case failedToStart(message: String)
        case saveFailed
    }

    // MARK: - Step
    /// What the user is on. The big button does something else on each.
    struct Step: Hashable {
        let exerciseID: UUID?
        let setNumber: Int
        let isResting: Bool
        let isPaused: Bool
    }

    // MARK: - Properties
    /// Kilograms.
    var weight: Double = 0
    var reps: Double = 1
    var isShowingExercises = false
    /// Shown while it isn't `nil`.
    var endQuestion: EndWorkoutQuestion?
    /// Goes up with each logged set, for its haptic.
    private(set) var loggedSetHaptic = 0
    private var stats: WorkoutStats?
    private var lastTimeSets = LastTimeSets.empty
    /// The sets as they were before discarding, so the screen doesn't empty while it slides away.
    private var discardedProgress: WorkoutProgress?

    @ObservationIgnored private let workout: any LiveWorkout
    @ObservationIgnored private let template: Workout
    @ObservationIgnored private let onMinimize: () -> Void
    @ObservationIgnored private var step: Step?
    @ObservationIgnored private var stepStart: ContinuousClock.Instant = .now
    /// What the numbers were set to for this set, to tell whether the user has changed them.
    @ObservationIgnored private var suggestedWeight: Double = 0
    @ObservationIgnored private var endAnswer: EndWorkoutQuestion.Answer?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    /// The big button ignores taps this soon after it changed. A double tap on Skip, or a rest that ends under
    /// the finger, would otherwise log a set, which can't be undone.
    private static let bottomButtonDelay: Duration = .seconds(0.5)

    // MARK: - Initializers
    init(
        workout: any LiveWorkout,
        template: Workout,
        statsService: any WorkoutStatsServiceProtocol,
        onMinimize: @escaping () -> Void
    ) {
        self.workout = workout
        self.template = template
        self.onMinimize = onMinimize
        subscribe(to: statsService)
    }

    // MARK: - Workout
    var workoutName: String {
        template.name
    }

    var screen: Screen {
        switch workout.lifecycle {
        case .idle, .starting, .active: .workout
        case .failedToStart(let message): .failedToStart(message: message)
        case .saving, .finished: .saving
        case .saveFailed: .saveFailed
        }
    }

    var isPaused: Bool {
        workout.isPaused
    }

    var heartRate: Int? {
        workout.currentHeartRate
    }

    /// Where the clock's seconds count from.
    var clockStart: Date {
        workout.workoutStartDate ?? progress?.startDate ?? .distantPast
    }

    var loggedSetCount: Int {
        progress?.loggedSetCount ?? 0
    }

    var totalSetCount: Int {
        progress?.totalSetCount ?? template.totalSets
    }

    var saveFailedMessage: String {
        loggedSetCount > 0
            ? "Your sets are in Sessions, but Apple Health hasn't saved this workout."
            : "Apple Health hasn't saved this workout."
    }

    func elapsedTime(at date: Date) -> TimeInterval {
        workout.elapsedTime(at: date)
    }

    private var progress: WorkoutProgress? {
        workout.progress ?? discardedProgress
    }

    // MARK: - Exercise
    var exercise: Exercise? {
        progress?.currentExercise
    }

    var isResting: Bool {
        progress?.isResting ?? false
    }

    var currentSetNumber: Int {
        progress?.currentSetNumber ?? 1
    }

    var plannedSetCount: Int {
        exercise?.numberOfSets ?? 0
    }

    /// The current exercise's logged sets.
    var loggedSets: [PerformedSet] {
        progress?.currentSets ?? []
    }

    /// "6 reps"
    var targetText: String {
        repsText(exercise?.setData.reps ?? 0)
    }

    /// The same set from the last time the exercise was done, or `nil` when it's new.
    var lastTimeSet: LastTimeSet? {
        guard let progress, let exercise else { return nil }
        return lastTimeSets.set(progress.currentSetNumberInWorkout, of: exercise)
    }

    /// A word above the numbers when this set is a special one.
    var hint: String? {
        if isLastSet {
            return "Last set. Logging it ends the workout."
        }
        if stats != nil, lastTimeSet == nil, loggedSets.isEmpty {
            return "New exercise. Leave 0 for body weight."
        }
        return nil
    }

    private var isLastSet: Bool {
        guard let progress else { return false }
        return progress.remainingExercises.isEmpty && currentSetNumber == plannedSetCount
    }

    // MARK: - Rest
    /// "Set 2 · 80 kg × 6"
    var justLoggedText: String {
        guard let set = loggedSets.last else { return "" }
        return "Set \(loggedSets.count) · \(LastTimeSet(reps: set.reps, weight: set.weight).text)"
    }

    /// "Next: set 3 · 6 reps". A rest is always between two sets of the same exercise.
    var nextSetText: String {
        "Next: set \(currentSetNumber) · \(targetText)"
    }

    var restStart: Date {
        progress?.restStartDate ?? .now
    }

    var restDuration: TimeInterval {
        exercise?.restBetweenSets ?? 0
    }

    func restRemaining(at date: Date) -> TimeInterval {
        progress?.restRemaining(at: date) ?? 0
    }

    // MARK: - Exercises
    /// "Exercises · 1 of 6"
    var exercisesTitle: String {
        guard let progress else { return "Exercises" }
        return "Exercises · \(progress.currentExerciseIndex + 1) of \(progress.exerciseQueue.count)"
    }

    var exerciseItems: [WorkoutExerciseItem] {
        progress.map { WorkoutExerciseItem.items(progress: $0, stats: stats) } ?? []
    }

    var canSwap: Bool {
        progress?.canSwap ?? false
    }

    /// What picking another exercise does, or why it can't be done now. `nil` on the last one.
    var exercisesFootnote: String? {
        guard let progress, let exercise, !progress.remainingExercises.isEmpty else { return nil }
        return canSwap
            ? "\(exercise.name) moves after the one you pick."
            : "Finish \(exercise.name) to choose what comes next."
    }

    // MARK: - Bar
    var bar: WorkoutBarContent {
        switch workout.lifecycle {
        case .saving, .finished:
            WorkoutBarContent(title: "Saving…", subtitle: workoutName, systemImage: "checkmark", clock: nil)
        case .saveFailed:
            WorkoutBarContent(
                title: "Not saved to Health",
                subtitle: workoutName,
                systemImage: "exclamationmark.triangle.fill",
                clock: nil
            )
        case .failedToStart:
            WorkoutBarContent(
                title: "Couldn't start",
                subtitle: workoutName,
                systemImage: "exclamationmark.triangle.fill",
                clock: nil
            )
        case .idle, .starting, .active:
            if isPaused {
                WorkoutBarContent(title: "Paused", subtitle: workoutName, systemImage: "pause.fill", clock: .elapsedTime)
            } else if isResting {
                WorkoutBarContent(title: "Rest", subtitle: nextSetText, systemImage: "timer", clock: .restCountdown)
            } else {
                WorkoutBarContent(
                    title: exercise?.name ?? workoutName,
                    subtitle: "Set \(currentSetNumber) of \(plannedSetCount)",
                    systemImage: "dumbbell.fill",
                    clock: .elapsedTime
                )
            }
        }
    }

    // MARK: - Steps
    var currentStep: Step {
        Step(
            exerciseID: progress?.currentExerciseID,
            setNumber: currentSetNumber,
            isResting: isResting,
            isPaused: isPaused
        )
    }

    /// Call whenever `currentStep` changes, and when the screen appears: puts the set's numbers in.
    func stepDidChange() {
        stepStart = .now
        let previousStep = step
        step = currentStep
        if previousStep?.exerciseID != currentStep.exerciseID || previousStep?.setNumber != currentStep.setNumber {
            suggestNumbers()
        }
    }

    // MARK: - Event Handlers
    func handleMinimizeTapped() {
        onMinimize()
    }

    func handlePauseTapped() {
        isPaused ? workout.resumeWorkout() : workout.pauseWorkout()
    }

    func handleLogSetTapped() {
        guard isBottomButtonReady, !isPaused, !isResting else { return }
        workout.logSet(reps: Int(LogNumberFormat.reps.normalized(reps)), weight: LogNumberFormat.weight.normalized(weight))
        loggedSetHaptic += 1
    }

    func handleSkipRestTapped() {
        guard isBottomButtonReady, isResting else { return }
        workout.finishRest()
    }

    func handleResumeTapped() {
        guard isBottomButtonReady, isPaused else { return }
        workout.resumeWorkout()
    }

    func handleExercisesTapped() {
        isShowingExercises = true
    }

    func handleExercisePicked(_ exercise: Exercise) {
        isShowingExercises = false
        workout.swapCurrentExercise(with: exercise)
    }

    func handleRetryTapped() {
        Task { await workout.startWorkout(template: template) }
    }

    /// Gives up on a workout that couldn't start. The sets of one that was resumed are kept.
    func handleBackTapped() {
        discardedProgress = progress
        if loggedSetCount > 0 {
            workout.putBackInterruptedWorkout()
        } else {
            workout.discardWorkout()
        }
    }

    // MARK: - Ending
    /// Ends and saves the workout, or asks first when there's little or nothing in it.
    func handleEndTapped() {
        guard workout.lifecycle.isInProgress else { return }
        endQuestion = .ifNeeded(loggedSetCount: loggedSetCount, elapsedTime: workout.elapsedTime(at: .now))
        if endQuestion == nil {
            workout.endWorkout()
        }
    }

    /// Closes the question. `endQuestionDidClose()` acts on the answer, so the full screen never closes while
    /// the question still is.
    func handleEndAnswer(_ answer: EndWorkoutQuestion.Answer) {
        endAnswer = answer
        endQuestion = nil
    }

    /// Without an answer the question was closed, and the workout carries on.
    func endQuestionDidClose() {
        guard let endAnswer else { return }
        self.endAnswer = nil

        switch endAnswer {
        case .save:
            workout.endWorkout()
        case .discard:
            discardedProgress = progress
            workout.discardActiveWorkout()
        }
    }

    // MARK: - Private Methods
    private var isBottomButtonReady: Bool {
        stepStart.duration(to: .now) >= Self.bottomButtonDelay
    }

    private func subscribe(to statsService: any WorkoutStatsServiceProtocol) {
        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.apply(stats)
            }
            .store(in: &cancellables)
    }

    /// Last time's weight can arrive after the first set is on screen. It doesn't replace one that was typed.
    private func apply(_ stats: WorkoutStats) {
        self.stats = stats
        lastTimeSets = stats.lastTimeSets(for: [template])
        if weight == suggestedWeight {
            suggestWeight()
        }
    }

    private func suggestNumbers() {
        reps = LogNumberFormat.reps.normalized(Double(exercise?.setData.reps ?? 1))
        suggestWeight()
    }

    private func suggestWeight() {
        guard let progress, let exercise else { return }
        // Both go through the same rounding, because `startingWeight` compares them.
        let step = 0.1
        let suggestion = lastTimeSets.startingWeight(
            forSet: progress.currentSetNumberInWorkout,
            of: exercise,
            after: progress.lastLoggedWeight?.rounded(toMultipleOf: step),
            step: step
        )
        suggestedWeight = LogNumberFormat.weight.normalized(suggestion)
        weight = suggestedWeight
    }

    private func repsText(_ reps: Int) -> String {
        "\(reps) \(reps == 1 ? "rep" : "reps")"
    }
}
