//
//  WorkoutProgress.swift
//  WorkoutApp
//

import Foundation

/// The user's progress through an active workout: the exercise queue, the exercises
/// already completed, and the sets logged for the current exercise.
///
/// A value type so `WorkoutManager` owns the single source of truth for the session,
/// independent of which views are on screen.
struct WorkoutProgress: Codable, Hashable {

    // MARK: - LogSetOutcome
    enum LogSetOutcome {
        case resting
        case nextExercise
        case workoutComplete
    }

    // MARK: - Properties
    let template: Workout
    let startDate: Date
    private(set) var exerciseQueue: [Exercise]
    private(set) var currentExerciseIndex = 0
    private(set) var currentExerciseID = UUID()
    private(set) var completedExercises: [PerformedExercise] = []
    private(set) var currentSets: [PerformedSet] = []
    private(set) var restStartDate: Date?
    /// Set while the workout is paused during a rest; the countdown is frozen.
    private(set) var restPauseDate: Date?
    /// Never `true` for a freestyle workout, which only ends when the user says so.
    private(set) var isComplete = false
    /// Optional, because progress saved before freestyle existed doesn't have it.
    private let isOpenEnded: Bool?

    // MARK: - Initializers
    init(template: Workout, startDate: Date, isFreestyle: Bool = false) {
        self.template = template
        self.isOpenEnded = isFreestyle
        self.startDate = startDate
        self.exerciseQueue = template.exercises
    }

    // MARK: - Computed Properties
    /// Nothing is planned: exercises are added along the way, and each can have any number of sets.
    var isFreestyle: Bool {
        isOpenEnded ?? false
    }

    /// `nil` in a freestyle workout before the first exercise is added, and between two of them.
    var currentExercise: Exercise? {
        exerciseQueue.indices.contains(currentExerciseIndex) ? exerciseQueue[currentExerciseIndex] : nil
    }

    var phase: ExercisePhase {
        restStartDate == nil ? .active : .resting
    }

    var isResting: Bool {
        restStartDate != nil
    }

    var isRestPaused: Bool {
        restPauseDate != nil
    }

    /// The 1-based number of the set the user is working on (or resting before).
    var currentSetNumber: Int {
        currentSets.count + 1
    }

    /// The set the user is working on (or resting before). Logging it makes this another one, for good.
    var currentSetID: WorkoutSetID {
        WorkoutSetID(exerciseID: currentExerciseID, number: currentSetNumber)
    }

    /// `currentSetNumber`, carrying on from the exercise's earlier sets when the workout lists it twice.
    /// Its last session counts them the same way.
    var currentSetNumberInWorkout: Int {
        // A freestyle workout lists an exercise once, and `currentSets` has all of its sets.
        guard !isFreestyle, let key = currentExercise?.key else { return currentSetNumber }
        let earlier = completedExercises.filter { $0.exercise.key == key }
        return earlier.reduce(currentSetNumber) { $0 + $1.sets.count }
    }

    var remainingExercises: [Exercise] {
        Array(exerciseQueue.dropFirst(currentExerciseIndex + 1))
    }

    /// The current exercise can be swapped only before any of its sets are logged. A freestyle workout switches
    /// at any time instead, with `switchExercise(to:at:)`.
    var canSwap: Bool {
        !isFreestyle && !isComplete && !isResting && currentSets.isEmpty && !remainingExercises.isEmpty
    }

    var lastLoggedWeight: Double? {
        currentSets.last?.weight
    }

    /// Whether "Next exercise" leads anywhere: to one that's lined up, or away from one that's done.
    var canMoveOn: Bool {
        isFreestyle && currentExercise != nil && (!currentSets.isEmpty || nextIndex != nil)
    }

    /// Completed exercises plus the in-progress exercise's logged sets, if it has any.
    var exercisesToSave: [PerformedExercise] {
        isFreestyle ? loggedExercises.map(\.plannedAsLogged) : loggedExercises
    }

    /// The plan the session is saved with. A freestyle workout gets one from what was logged.
    var planToSave: Workout {
        guard isFreestyle else { return template }
        return Workout(id: template.id, name: template.name, exercises: exercisesToSave.map(\.exercise))
    }

    var loggedSetCount: Int {
        loggedExercises.reduce(0) { $0 + $1.sets.count }
    }

    /// Every planned set in the workout, logged or not. 0 for a freestyle workout.
    var totalSetCount: Int {
        template.totalSets
    }

    // MARK: - Public Methods
    func isLogged(_ set: WorkoutSetID) -> Bool {
        loggedExercises.contains { $0.id == set.exerciseID && $0.sets.count >= set.number }
    }

    /// Logs a set for the current exercise, then starts a rest, moves to the next
    /// exercise, or completes the workout. Returns `nil` if no set can be logged.
    mutating func logSet(reps: Int, weight: Double, at date: Date) -> LogSetOutcome? {
        guard !isComplete, !isResting, let exercise = currentExercise else { return nil }

        currentSets.append(
            PerformedSet(id: UUID(), set: exercise.setData, reps: reps, weight: weight, restTime: 0)
        )

        if isFreestyle || currentSets.count < exercise.numberOfSets {
            restStartDate = date
            restPauseDate = nil
            return .resting
        }

        completeCurrentExercise()
        return isComplete ? .workoutComplete : .nextExercise
    }

    /// Ends the current rest and records its duration (excluding pauses) on the last logged set.
    mutating func finishRest(at date: Date) {
        guard !currentSets.isEmpty, let elapsed = restElapsed(at: date) else { return }
        currentSets[currentSets.count - 1].restTime = elapsed
        restStartDate = nil
        restPauseDate = nil
    }

    mutating func pauseRest(at date: Date) {
        guard isResting, restPauseDate == nil else { return }
        restPauseDate = date
    }

    /// Resumes the countdown, shifting the rest start by the time spent paused.
    mutating func resumeRest(at date: Date) {
        guard let restStartDate, let restPauseDate else { return }
        self.restStartDate = restStartDate.addingTimeInterval(max(0, date.timeIntervalSince(restPauseDate)))
        self.restPauseDate = nil
    }

    /// How long the rest has lasted, without pauses. `nil` when there's none.
    func restElapsed(at date: Date) -> TimeInterval? {
        guard let restStartDate else { return nil }
        return max(0, (restPauseDate ?? date).timeIntervalSince(restStartDate))
    }

    func restRemaining(at date: Date) -> TimeInterval {
        guard let elapsed = restElapsed(at: date), let exercise = currentExercise else { return 0 }
        return max(0, exercise.restBetweenSets - elapsed)
    }

    func restProgress(at date: Date) -> Double {
        guard let elapsed = restElapsed(at: date), let exercise = currentExercise, exercise.restBetweenSets > 0 else {
            return 1
        }
        return min(1, elapsed / exercise.restBetweenSets)
    }

    /// Moves `chosen` (a later exercise in the queue) into the current slot; the
    /// current exercise becomes the next one.
    mutating func swapCurrentExercise(with chosen: Exercise) {
        guard canSwap,
              let chosenIndex = exerciseQueue[(currentExerciseIndex + 1)...].firstIndex(where: { $0.id == chosen.id })
        else { return }

        let exercise = exerciseQueue.remove(at: chosenIndex)
        exerciseQueue.insert(exercise, at: currentExerciseIndex)
        currentExerciseID = UUID()
    }

    // MARK: - Live link
    /// A copy for the iPhone to show. The exercises leave out their instructions and images, which are most of
    /// their size: Apple allows 100 KB in 10 seconds, and an exercise can be in the plan, the queue and the
    /// completed ones.
    var withoutExerciseDetails: WorkoutProgress {
        var copy = WorkoutProgress(
            template: Workout(
                id: template.id,
                name: template.name,
                exercises: template.exercises.map(\.withoutDetails)
            ),
            startDate: startDate,
            isFreestyle: isFreestyle
        )
        copy.exerciseQueue = exerciseQueue.map(\.withoutDetails)
        copy.currentExerciseIndex = currentExerciseIndex
        copy.currentExerciseID = currentExerciseID
        copy.completedExercises = completedExercises.map {
            PerformedExercise(id: $0.id, exercise: $0.exercise.withoutDetails, sets: $0.sets)
        }
        copy.currentSets = currentSets
        copy.restStartDate = restStartDate
        copy.restPauseDate = restPauseDate
        copy.isComplete = isComplete
        return copy
    }

    // MARK: - Freestyle
    /// The sets logged so far for one of the added exercises.
    func loggedSets(of exercise: Exercise) -> [PerformedSet] {
        loggedExercises.first { $0.exercise.id == exercise.id }?.sets ?? []
    }

    /// Whether it was added already, now or as the same exercise picked again.
    func contains(_ exercise: Exercise) -> Bool {
        exerciseQueue.contains { $0.id == exercise.id || $0.key == exercise.key }
    }

    /// Lines the exercises up after the others. The first one starts right away when there's no current one.
    /// One that's already in the workout isn't added again: its sets carry on when it's switched to.
    mutating func addExercises(_ exercises: [Exercise]) {
        guard isFreestyle else { return }
        let hadCurrentExercise = currentExercise != nil
        let firstNewIndex = exerciseQueue.count
        for exercise in exercises where !contains(exercise) {
            exerciseQueue.append(exercise)
        }
        if !hadCurrentExercise, exerciseQueue.count > firstNewIndex {
            startExercise(at: firstNewIndex)
        }
    }

    /// Goes to the next exercise without sets, or to none when there isn't one. Ends the rest.
    mutating func moveToNextExercise(at date: Date) {
        guard canMoveOn else { return }
        let next = nextIndex
        leaveCurrentExercise(at: date)
        startExercise(at: next)
    }

    /// Goes to any of the added exercises. One that has sets already carries on from them. Ends the rest.
    mutating func switchExercise(to exercise: Exercise, at date: Date) {
        guard isFreestyle, exercise.id != currentExercise?.id,
              let index = exerciseQueue.firstIndex(where: { $0.id == exercise.id }) else { return }
        leaveCurrentExercise(at: date)
        startExercise(at: index)
    }

    /// Takes out an exercise that has no logged sets. Without the current one, the next takes its place.
    mutating func removeExercise(_ exercise: Exercise) {
        guard isFreestyle, loggedSets(of: exercise).isEmpty,
              let index = exerciseQueue.firstIndex(where: { $0.id == exercise.id }) else { return }
        if index == currentExerciseIndex {
            let next = nextIndex.map { $0 > index ? $0 - 1 : $0 }
            exerciseQueue.remove(at: index)
            startExercise(at: next)
        } else {
            exerciseQueue.remove(at: index)
            if index < currentExerciseIndex {
                currentExerciseIndex -= 1
            }
        }
    }

    /// Sets the rest of the current exercise, also of a rest that's running, and of the exercises without sets.
    /// The others keep the rest they were done with.
    mutating func setRestTime(_ restTime: TimeInterval) {
        guard isFreestyle, let currentID = currentExercise?.id else { return }
        exerciseQueue = exerciseQueue.map { exercise in
            exercise.id == currentID || loggedSets(of: exercise).isEmpty ? exercise.resting(for: restTime) : exercise
        }
    }

    // MARK: - Private Properties
    /// Every exercise with logged sets, as they were logged. One that a freestyle workout came back to keeps its
    /// place, and is in `completedExercises` with the sets from before.
    private var loggedExercises: [PerformedExercise] {
        guard !isComplete, let exercise = currentExercise, !currentSets.isEmpty else {
            return completedExercises
        }
        let current = PerformedExercise(id: currentExerciseID, exercise: exercise, sets: currentSets)
        var exercises = completedExercises
        if let index = exercises.firstIndex(where: { $0.id == currentExerciseID }) {
            exercises[index] = current
        } else {
            exercises.append(current)
        }
        return exercises
    }

    /// The first exercise without sets after the current one, or else from the start.
    private var nextIndex: Int? {
        let indices = exerciseQueue.indices
        let others = indices.filter { $0 > currentExerciseIndex } + indices.filter { $0 < currentExerciseIndex }
        return others.first { loggedSets(of: exerciseQueue[$0]).isEmpty }
    }

    // MARK: - Private Methods
    /// Puts the current exercise's sets away with the completed ones.
    private mutating func leaveCurrentExercise(at date: Date) {
        finishRest(at: date)
        completedExercises = loggedExercises
        currentSets = []
    }

    /// - Parameter index: `nil` for no exercise.
    private mutating func startExercise(at index: Int?) {
        currentExerciseIndex = index ?? exerciseQueue.count
        let earlier = completedExercises.first { $0.exercise.id == currentExercise?.id }
        currentExerciseID = earlier?.id ?? UUID()
        currentSets = earlier?.sets ?? []
    }

    private mutating func completeCurrentExercise() {
        guard let exercise = currentExercise else { return }

        completedExercises.append(PerformedExercise(id: currentExerciseID, exercise: exercise, sets: currentSets))
        currentSets = []
        restStartDate = nil
        restPauseDate = nil

        if currentExerciseIndex + 1 < exerciseQueue.count {
            currentExerciseIndex += 1
            currentExerciseID = UUID()
        } else {
            isComplete = true
        }
    }
}
