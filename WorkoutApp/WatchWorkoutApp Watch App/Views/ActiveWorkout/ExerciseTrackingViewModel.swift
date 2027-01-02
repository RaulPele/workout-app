//
//  ExerciseTrackingViewModel.swift
//  WatchWorkoutApp Watch App
//

import Foundation
import WatchKit

/// Screen state for exercise tracking. Workout progress itself lives in
/// `WorkoutManager.progress`; this view model only holds input and sheet state.
@MainActor @Observable
final class ExerciseTrackingViewModel {

    // MARK: - Properties
    static let repsRange = 1.0...999.0
    static let repsStep = 1.0
    static let weightRange = 0.0...999.0
    static let weightStep = 0.5

    var currentReps: Double = 0
    var currentWeight: Double = 0
    var showingLogSheet = false
    var showingSwapSheet = false
    /// The set that the log sheet is for. It can be logged on the iPhone while the sheet is open.
    @ObservationIgnored private var openedSet: WorkoutSetID?
    @ObservationIgnored private var pendingSet: (id: WorkoutSetID, reps: Int, weight: Double)?
    private let workoutManager: WorkoutManager
    private let workoutLibrary: WorkoutLibrary

    // MARK: - Computed Properties
    var exercise: Exercise? {
        progress?.currentExercise
    }

    var phase: ExercisePhase {
        progress?.phase ?? .active
    }

    var currentSet: Int {
        progress?.currentSetNumber ?? 1
    }

    /// Changes with every set that's logged, here or on the iPhone.
    var currentSetID: WorkoutSetID? {
        progress?.currentSetID
    }

    var totalSets: Int {
        exercise?.numberOfSets ?? 0
    }

    var targetReps: Int {
        exercise?.setData.reps ?? 0
    }

    /// The same set from the last time the exercise was done, or `nil` when it's new.
    var lastTimeSet: LastTimeSet? {
        guard let progress, let exercise else { return nil }
        return workoutLibrary.lastTimeSets.set(progress.currentSetNumberInWorkout, of: exercise)
    }

    var restStartDate: Date? {
        progress?.restStartDate
    }

    var restDuration: TimeInterval {
        exercise?.restBetweenSets ?? 0
    }

    /// What comes after the rest, such as "Next: set 3 · 6 reps". A rest is always between two sets of
    /// the same exercise.
    var nextSetSummary: String {
        "Next: set \(currentSet) · \(targetReps) \(targetReps == 1 ? "rep" : "reps")"
    }

    var canSwap: Bool {
        progress?.canSwap ?? false
    }

    var remainingExercises: [Exercise] {
        progress?.remainingExercises ?? []
    }

    var isInProgress: Bool {
        workoutManager.lifecycle.isInProgress
    }

    private var progress: WorkoutProgress? {
        workoutManager.progress
    }

    /// The target. Without one, as many as in the set before, or as last time for the first set.
    private func suggestedReps(for exercise: Exercise) -> Int {
        guard let progress, progress.isFreestyle else { return exercise.setData.reps }
        return progress.currentSets.last?.reps ?? lastTimeSet?.reps ?? exercise.setData.reps
    }

    // MARK: - Initializers
    init(workoutManager: WorkoutManager, workoutLibrary: WorkoutLibrary) {
        self.workoutManager = workoutManager
        self.workoutLibrary = workoutLibrary
    }

    // MARK: - Public Methods
    func openLogSheet() {
        guard let progress, let exercise, phase == .active else { return }
        currentReps = Double(suggestedReps(for: exercise))
        currentWeight = workoutLibrary.lastTimeSets.startingWeight(
            forSet: progress.currentSetNumberInWorkout,
            of: exercise,
            after: progress.lastLoggedWeight,
            step: Self.weightStep
        )
        openedSet = progress.currentSetID
        showingLogSheet = true
    }

    func openSwapSheet() {
        guard canSwap else { return }
        showingSwapSheet = true
    }

    /// Queues the set and closes the sheet. The set is logged in `logSheetDidDismiss()`
    /// so the summary sheet, shown after the final set, never presents mid-dismissal.
    func saveSet() {
        guard let openedSet else { return }
        pendingSet = (
            id: openedSet,
            reps: Int(currentReps.rounded(toMultipleOf: Self.repsStep)),
            weight: currentWeight.rounded(toMultipleOf: Self.weightStep)
        )
        showingLogSheet = false
    }

    func logSheetDidDismiss() {
        guard let pendingSet else { return }
        self.pendingSet = nil
        if workoutManager.logSet(pendingSet.id, reps: pendingSet.reps, weight: pendingSet.weight) {
            WKInterfaceDevice.current().play(.success)
        }
    }

    /// Call when `currentSetID` or `isInProgress` changes. The iPhone may have logged the set, swapped the
    /// exercise or ended the workout: a sheet about how it was before closes, and makes way for the summary.
    func workoutDidChange() {
        if showingLogSheet, !isInProgress || currentSetID != openedSet {
            showingLogSheet = false
        }
        if showingSwapSheet, !isInProgress || !canSwap {
            showingSwapSheet = false
        }
    }

    func skipRest() {
        workoutManager.finishRest()
    }

    func swap(to exercise: Exercise) {
        showingSwapSheet = false
        workoutManager.swapCurrentExercise(with: exercise)
    }

    func restRemaining(at date: Date) -> TimeInterval {
        progress?.restRemaining(at: date) ?? 0
    }

    func restProgress(at date: Date) -> Double {
        progress?.restProgress(at: date) ?? 1
    }
}
