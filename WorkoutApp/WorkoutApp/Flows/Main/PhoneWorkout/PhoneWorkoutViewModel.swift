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
/// A workout running on the iPhone, or on the Watch and followed here, for its full screen and for the bar above
/// the tabs. The workout itself lives in `LiveWorkout`; this holds what's on screen: the numbers about to be
/// logged, and what's open.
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
    /// Nothing is planned: exercises are added along the way, and each can have any number of sets.
    let isFreestyle: Bool
    /// Kilograms.
    var weight: Double = 0
    var reps: Double = 1
    var isShowingExercises = false
    /// The exercise picker of a freestyle workout, over the workout or over its exercise list.
    var isAddingExercises = false
    var isAddingExercisesToList = false
    /// Changing the rest time of a freestyle workout. Shown while it isn't `nil`.
    var restTimePicker: RestTimeViewModel?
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
    @ObservationIgnored private let restSetting: FreestyleRestSetting
    @ObservationIgnored private let onMinimize: () -> Void
    @ObservationIgnored private var step: Step?
    @ObservationIgnored private var stepStart: ContinuousClock.Instant = .now
    /// What the numbers were set to for this set, to tell whether the user has changed them.
    @ObservationIgnored private var suggestedWeight: Double = 0
    @ObservationIgnored private var suggestedReps: Double = 1
    /// A set the Watch was asked to log, until it has.
    @ObservationIgnored private var sentSet: WorkoutSetID?
    @ObservationIgnored private var endAnswer: EndWorkoutQuestion.Answer?
    /// How many sets the question said there were.
    @ObservationIgnored private var askedSetCount = 0
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    /// The big button ignores taps this soon after it changed. A double tap on Skip, or a rest that ends under
    /// the finger, would otherwise log a set, which can't be undone.
    private static let bottomButtonDelay: Duration = .seconds(0.5)

    // MARK: - Initializers
    init(
        workout: any LiveWorkout,
        template: Workout,
        isFreestyle: Bool = false,
        statsService: any WorkoutStatsServiceProtocol,
        restSetting: FreestyleRestSetting = FreestyleRestSetting(),
        onMinimize: @escaping () -> Void
    ) {
        self.workout = workout
        self.template = template
        self.isFreestyle = isFreestyle
        self.restSetting = restSetting
        self.onMinimize = onMinimize
        subscribe(to: statsService)
    }

    // MARK: - Workout
    var workoutName: String {
        template.name
    }

    /// It runs on the Watch, which is asked for everything that's done here.
    var isOnWatch: Bool {
        workout.watchConnection != nil
    }

    /// The Watch was asked for something, and hasn't confirmed it yet.
    var isSending: Bool {
        workout.watchRequest?.isSending == true
    }

    /// Whether anything can be logged or changed now. Always so for a workout on this iPhone.
    var canControl: Bool {
        !isSending && lostSince == nil
    }

    /// Why what was asked of the Watch isn't done. Not while the connection is lost, which says enough.
    var watchNotice: WatchNotice? {
        lostSince == nil ? WatchNotice(state: workout.watchRequest) : nil
    }

    /// The Watch didn't answer to what the big button does now.
    var canTryAgain: Bool {
        guard case .noAnswer(let action) = workout.watchRequest, lostSince == nil else { return false }
        switch action {
        case .logSet: return !isPaused && !isResting
        case .skipRest: return !isPaused && isResting
        case .resume: return isPaused
        case .swapExercise, .pause, .end, .discard,
             .addExercises, .moveToNextExercise, .switchExercise, .removeExercise, .setRestTime: return false
        }
    }

    /// When the Watch last said something, if the connection was lost since. `nil` while it's connected.
    var lostSince: Date? {
        guard case .lost(let lastUpdate) = workout.watchConnection else { return nil }
        return lastUpdate
    }

    /// The clocks stand still, also when nobody knows how the workout went on.
    var isClockStopped: Bool {
        isPaused || lostSince != nil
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

    var activeEnergy: Int? {
        workout.currentActiveEnergy
    }

    /// Where the clock's seconds count from.
    var clockStart: Date {
        workout.workoutStartDate ?? progress?.startDate ?? .distantPast
    }

    var loggedSetCount: Int {
        progress?.loggedSetCount ?? 0
    }

    /// `nil` when nothing is planned.
    var totalSetCount: Int? {
        isFreestyle ? nil : progress?.totalSetCount ?? template.totalSets
    }

    var saveFailedMessage: String {
        loggedSetCount > 0
            ? "Your sets are in Sessions, but Apple Health hasn't saved this workout."
            : "Apple Health hasn't saved this workout."
    }

    func elapsedTime(at date: Date) -> TimeInterval {
        workout.elapsedTime(at: lostSince ?? date)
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

    /// `nil` when nothing is planned.
    var plannedSetCount: Int? {
        isFreestyle ? nil : exercise?.numberOfSets ?? 0
    }

    /// "Set 2 of 4", or "Set 2" when nothing is planned.
    var setText: String {
        ["Set \(currentSetNumber)", plannedSetCount.map { "of \($0)" }].compactMap(\.self).joined(separator: " ")
    }

    /// A freestyle workout has none before the first is added, and between two of them.
    var needsExercise: Bool {
        isFreestyle && exercise == nil
    }

    /// The current exercise's logged sets.
    var loggedSets: [PerformedSet] {
        progress?.currentSets ?? []
    }

    /// "6 reps", or `nil` when nothing is planned.
    var targetText: String? {
        isFreestyle ? nil : repsText(exercise?.setData.reps ?? 0)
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
        guard !isFreestyle, let progress else { return false }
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
        ["Next: set \(currentSetNumber)", targetText].compactMap(\.self).joined(separator: " · ")
    }

    var restStart: Date {
        progress?.restStartDate ?? .now
    }

    var restDuration: TimeInterval {
        exercise?.restBetweenSets ?? 0
    }

    /// Only for a freestyle workout: a planned one has its rest times from its template.
    var canChangeRestTime: Bool {
        isFreestyle
    }

    func restRemaining(at date: Date) -> TimeInterval {
        progress?.restRemaining(at: lostSince ?? date) ?? 0
    }

    // MARK: - Exercises
    /// "Exercises · 1 of 6", or "Exercises" when nothing is planned.
    var exercisesTitle: String {
        guard !isFreestyle, let progress else { return "Exercises" }
        return "Exercises · \(progress.currentExerciseIndex + 1) of \(progress.exerciseQueue.count)"
    }

    var exerciseItems: [WorkoutExerciseItem] {
        progress.map { WorkoutExerciseItem.items(progress: $0, stats: stats) } ?? []
    }

    var canSwap: Bool {
        canControl && progress?.canSwap == true
    }

    /// Whether the exercise can be done now. In a freestyle workout that's any other one, at any time.
    func canPick(_ item: WorkoutExerciseItem) -> Bool {
        isFreestyle ? canControl && item.state != .current : item.state == .later && canSwap
    }

    /// Only a freestyle workout's exercises can be removed, and only before their first set.
    func canRemove(_ item: WorkoutExerciseItem) -> Bool {
        isFreestyle && canControl && progress?.loggedSets(of: item.exercise).isEmpty == true
    }

    /// Whether "Next exercise" leads anywhere.
    var canMoveOn: Bool {
        progress?.canMoveOn ?? false
    }

    var definitionIDsInWorkout: Set<String> {
        Set(progress?.exerciseQueue.map(\.definition.id) ?? [])
    }

    /// "2 exercises · 8 sets"
    var doneSummary: String {
        let count = exerciseItems.count { $0.state == .done }
        return "\(count) \(count == 1 ? "exercise" : "exercises") · \(loggedSetCount) \(loggedSetCount == 1 ? "set" : "sets")"
    }

    /// What picking another exercise does, or why it can't be done now. `nil` on the last one.
    var exercisesFootnote: String? {
        guard canControl, !isFreestyle, let progress, let exercise, !progress.remainingExercises.isEmpty else { return nil }
        return canSwap
            ? "\(exercise.name) moves after the one you pick."
            : "Finish \(exercise.name) to choose what comes next."
    }

    // MARK: - Bar
    var bar: WorkoutBarContent {
        isOnWatch ? watchBar : phoneBar
    }

    private var watchBar: WorkoutBarContent {
        if let lostSince {
            let time = lostSince.formatted(.dateTime.hour().minute())
            return WorkoutBarContent(
                title: "Not connected to your Watch",
                subtitle: "\(workoutName) · Last update \(time)",
                systemImage: "exclamationmark.triangle",
                clock: nil,
                isMuted: true
            )
        }
        if isResting, !isPaused {
            return WorkoutBarContent(title: "Rest", subtitle: nextSetText, systemImage: "applewatch", clock: .restCountdown)
        }
        if needsExercise, !isPaused {
            return WorkoutBarContent(
                title: loggedSetCount == 0 ? "Add your first exercise" : "What’s next?",
                subtitle: "\(workoutName) · On your Apple Watch",
                systemImage: "applewatch",
                clock: .elapsedTime
            )
        }
        return WorkoutBarContent(
            title: isPaused ? "Paused" : exercise?.name ?? workoutName,
            subtitle: "\(isPaused ? workoutName : setText) · On your Apple Watch",
            systemImage: "applewatch",
            clock: .elapsedTime
        )
    }

    private var phoneBar: WorkoutBarContent {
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
            } else if needsExercise {
                WorkoutBarContent(
                    title: workoutName,
                    subtitle: loggedSetCount == 0 ? "Add your first exercise" : "What’s next?",
                    systemImage: "plus",
                    clock: .elapsedTime
                )
            } else {
                WorkoutBarContent(
                    title: exercise?.name ?? workoutName,
                    subtitle: setText,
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
        if isFreestyle {
            updateLastTimeSets() // the Watch's exercises only get here once it has added them
        }
        if previousStep?.exerciseID != currentStep.exerciseID || previousStep?.setNumber != currentStep.setNumber {
            suggestNumbers()
        }
        if let sentSet, progress?.isLogged(sentSet) == true {
            self.sentSet = nil
            loggedSetHaptic += 1
        }
    }

    /// Call when `loggedSetCount` changes. The question before ending was about the sets there were: one that the
    /// Watch logged meanwhile mustn't be thrown away with them.
    func loggedSetCountDidChange() {
        if let endQuestion, endQuestion.loggedSetCount != loggedSetCount {
            self.endQuestion = nil
        }
    }

    // MARK: - Event Handlers
    func handleMinimizeTapped() {
        sentSet = nil // its haptic would come when this is opened again
        onMinimize()
    }

    func handlePauseTapped() {
        guard canControl else { return }
        isPaused ? workout.resumeWorkout() : workout.pauseWorkout()
    }

    func handleLogSetTapped() {
        guard isBottomButtonReady, canControl, !isPaused, !isResting, let set = progress?.currentSetID else { return }
        let isLogged = workout.logSet(
            set,
            reps: Int(LogNumberFormat.reps.normalized(reps)),
            weight: LogNumberFormat.weight.normalized(weight)
        )
        if isLogged {
            loggedSetHaptic += 1
        } else if isSending {
            sentSet = set
        }
    }

    func handleSkipRestTapped() {
        guard isBottomButtonReady, canControl, isResting else { return }
        workout.finishRest()
    }

    /// Only a freestyle workout's rest can be changed: a planned one has it from its template.
    func handleRestTimeTapped() {
        guard isFreestyle, isResting, canControl else { return }
        restTimePicker = RestTimeViewModel(workout: workout, setting: restSetting) { [weak self] in
            self?.restTimePicker = nil
        }
    }

    func handleResumeTapped() {
        guard isBottomButtonReady, canControl, isPaused else { return }
        workout.resumeWorkout()
    }

    func handleExercisesTapped() {
        isShowingExercises = true
    }

    func handleExercisePicked(_ exercise: Exercise) {
        isShowingExercises = false
        if isFreestyle {
            workout.switchExercise(to: exercise)
        } else {
            workout.swapCurrentExercise(with: exercise)
        }
    }

    func handleAddExercisesTapped() {
        isAddingExercises = true
    }

    func handleAddExercisesToListTapped() {
        isAddingExercisesToList = true
    }

    /// They get the rest that was picked last, and the reps of a new exercise in the workout editor. The reps
    /// are only where the first set starts when the exercise is new.
    func handleExercisesAdded(_ definitions: [ExerciseDefinition]) {
        workout.addExercises(definitions.map { definition in
            var draft = ExerciseDraft(definition: definition)
            draft.restSeconds = restSetting.seconds
            return draft.exercise
        })
        updateLastTimeSets()
    }

    func handleRemoveTapped(_ exercise: Exercise) {
        workout.removeExercise(exercise)
    }

    /// Ignores a second tap right after the first, which would skip an exercise.
    func handleNextExerciseTapped() {
        guard isBottomButtonReady, canControl else { return }
        workout.moveToNextExercise()
    }

    func handleRetryTapped() {
        Task { await workout.startWorkout(template: template, isFreestyle: isFreestyle) }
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
        guard workout.lifecycle.isInProgress, canControl else { return }
        endQuestion = .ifNeeded(loggedSetCount: loggedSetCount, elapsedTime: workout.elapsedTime(at: .now))
        if endQuestion == nil {
            workout.endWorkout()
        }
    }

    /// Closes the question. `endQuestionDidClose()` acts on the answer, so the full screen never closes while
    /// the question still is.
    func handleEndAnswer(_ answer: EndWorkoutQuestion.Answer) {
        askedSetCount = endQuestion?.loggedSetCount ?? 0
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
            guard askedSetCount == loggedSetCount else { return } // see `loggedSetCountDidChange()`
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

    /// Last time's numbers can arrive after the first set is on screen. They don't replace ones that were typed.
    private func apply(_ stats: WorkoutStats) {
        self.stats = stats
        updateLastTimeSets()
        if weight == suggestedWeight {
            suggestWeight()
        }
        if reps == suggestedReps {
            suggestReps()
        }
    }

    /// Call when exercises were added too: a freestyle workout's aren't in the template.
    private func updateLastTimeSets() {
        guard let stats else { return }
        let plan = isFreestyle
            ? Workout(id: template.id, name: template.name, exercises: progress?.exerciseQueue ?? [])
            : template
        lastTimeSets = stats.lastTimeSets(for: [plan])
    }

    private func suggestNumbers() {
        suggestReps()
        suggestWeight()
    }

    /// The target. Without one, as many as in the set before, or as last time for the first set.
    private func suggestReps() {
        let target = exercise?.setData.reps ?? 1
        let suggestion = isFreestyle ? loggedSets.last?.reps ?? lastTimeSet?.reps ?? target : target
        suggestedReps = LogNumberFormat.reps.normalized(Double(suggestion))
        reps = suggestedReps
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
