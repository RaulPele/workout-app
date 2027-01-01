//
//  MockedLiveWorkout.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation
import Observation

// MARK: - MockedLiveWorkout
/// A workout that runs in memory, for previews: sets can be logged, rests skipped and exercises swapped, but
/// nothing reaches Apple Health or Sessions. Its clock starts at `elapsed`, and a rest doesn't end by itself.
@MainActor
@Observable
final class MockedLiveWorkout: LiveWorkout {

    // MARK: - Properties
    private(set) var lifecycle: WorkoutLifecycle
    private(set) var progress: WorkoutProgress?
    private(set) var isPaused: Bool
    private(set) var currentHeartRate: Int?
    let currentActiveEnergy: Int?
    let watchConnection: WatchConnection?
    let watchRequest: WatchRequestState?
    private(set) var interruptedProgress: WorkoutProgress?
    private(set) var workoutStartDate: Date?

    // MARK: - Initializers
    init(
        progress: WorkoutProgress? = nil,
        interruptedProgress: WorkoutProgress? = nil,
        lifecycle: WorkoutLifecycle? = nil,
        isPaused: Bool = false,
        heartRate: Int? = nil,
        activeEnergy: Int? = nil,
        watchConnection: WatchConnection? = nil,
        watchRequest: WatchRequestState? = nil,
        elapsed: TimeInterval = 432
    ) {
        self.progress = progress
        self.interruptedProgress = interruptedProgress
        self.lifecycle = lifecycle ?? (progress == nil ? .idle : .active)
        self.isPaused = isPaused
        self.currentHeartRate = heartRate
        self.currentActiveEnergy = activeEnergy
        self.watchConnection = watchConnection
        self.watchRequest = watchRequest
        self.workoutStartDate = progress == nil ? nil : .now.addingTimeInterval(-elapsed)
    }

    // MARK: - LiveWorkout
    func elapsedTime(at date: Date) -> TimeInterval {
        workoutStartDate.map { max(0, date.timeIntervalSince($0)) } ?? 0
    }

    func startWorkout(template: Workout, isFreestyle: Bool) async {
        progress = progress ?? WorkoutProgress(template: template, startDate: .now, isFreestyle: isFreestyle)
        workoutStartDate = .now
        lifecycle = .active
    }

    func discardWorkout() {
        reset()
    }

    func putBackInterruptedWorkout() {
        interruptedProgress = progress
        reset()
    }

    func recoverActiveWorkout() async {}

    func waitForRecovery() async {}

    func resumeInterruptedWorkout(_ interrupted: WorkoutProgress) {
        interruptedProgress = nil
        progress = interrupted
    }

    func discardUnfinishedWorkout() {
        interruptedProgress = nil
    }

    func forgetHeartRate() {
        currentHeartRate = nil
    }

    @discardableResult
    func logSet(_ set: WorkoutSetID, reps: Int, weight: Double) -> Bool {
        guard progress?.currentSetID == set,
              let outcome = progress?.logSet(reps: reps, weight: weight, at: .now) else { return false }
        if outcome == .workoutComplete {
            endWorkout()
        }
        return true
    }

    func finishRest() {
        progress?.finishRest(at: .now)
    }

    func swapCurrentExercise(with exercise: Exercise) {
        progress?.swapCurrentExercise(with: exercise)
    }

    func addExercises(_ exercises: [Exercise]) {
        progress?.addExercises(exercises)
    }

    func moveToNextExercise() {
        progress?.moveToNextExercise(at: .now)
    }

    func switchExercise(to exercise: Exercise) {
        progress?.switchExercise(to: exercise, at: .now)
    }

    func removeExercise(_ exercise: Exercise) {
        progress?.removeExercise(exercise)
    }

    func setRestTime(_ restTime: TimeInterval) {
        progress?.setRestTime(restTime)
        if let progress, progress.isResting, progress.restRemaining(at: .now) == 0 {
            finishRest()
        }
    }

    func pauseWorkout() {
        isPaused = true
        progress?.pauseRest(at: .now)
    }

    func resumeWorkout() {
        isPaused = false
        progress?.resumeRest(at: .now)
    }

    func endWorkout() {
        lifecycle = .finished
    }

    func discardActiveWorkout() {
        reset()
    }

    func dismissSummary() {
        reset()
    }

    // MARK: - Private Methods
    private func reset() {
        lifecycle = .idle
        progress = nil
        workoutStartDate = nil
        isPaused = false
    }
}
