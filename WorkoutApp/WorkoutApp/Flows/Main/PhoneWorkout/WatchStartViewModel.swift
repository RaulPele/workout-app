//
//  WatchStartViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation
import Observation

// MARK: - WatchStartViewModel
/// A workout that's being started on the Watch: waiting for it to answer, or what to do when it doesn't.
/// `PhoneWorkoutPresenter` replaces it once the Watch sends the workout.
@MainActor
@Observable
final class WatchStartViewModel {

    // MARK: - Properties
    private var startID: WorkoutStartRequest.ID?
    private var isOutOfTime = false

    @ObservationIgnored private let workout: Workout
    @ObservationIgnored private let isFreestyle: Bool
    @ObservationIgnored private let starter: any WatchWorkoutStarting
    @ObservationIgnored private let onCancel: () -> Void
    @ObservationIgnored private let onStartHere: () -> Void
    @ObservationIgnored private var timeLimitTask: Task<Void, Never>?

    // MARK: - Computed Properties
    /// `nil` while the Watch still has time to answer.
    var problem: WatchStartProblem? {
        let workoutName = isFreestyle ? nil : workout.name
        if let refusal = starter.refusal, refusal.startID == startID {
            return WatchStartProblem(reason: refusal.reason, workoutName: workoutName)
        }
        return isOutOfTime ? WatchStartProblem(reason: nil, workoutName: workoutName) : nil
    }

    var message: String {
        "\(workout.name) opens there in a moment."
    }

    // MARK: - Initializers
    init(
        workout: Workout,
        isFreestyle: Bool,
        starter: any WatchWorkoutStarting,
        onCancel: @escaping () -> Void,
        onStartHere: @escaping () -> Void
    ) {
        self.workout = workout
        self.isFreestyle = isFreestyle
        self.starter = starter
        self.onCancel = onCancel
        self.onStartHere = onStartHere
    }

    // MARK: - Public Methods
    func start() {
        giveUp()
        isOutOfTime = false
        let id = starter.start(workout, isFreestyle: isFreestyle)
        startID = id
        timeLimitTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(WorkoutStartRequest.answerTime))
            } catch {
                return // it answered, or nobody waits for it any more
            }
            self?.starter.stopWaiting(for: id)
            self?.isOutOfTime = true
        }
    }

    /// The Watch has a workout now.
    func watchDidAnswer() {
        timeLimitTask?.cancel()
        if let startID {
            starter.stopWaiting(for: startID)
        }
    }

    // MARK: - Event Handlers
    func handleTryAgainTapped() {
        start()
    }

    func handleCancelTapped() {
        giveUp()
        onCancel()
    }

    func handleStartHereTapped() {
        giveUp()
        onStartHere()
    }

    // MARK: - Private Methods
    private func giveUp() {
        timeLimitTask?.cancel()
        if let startID {
            starter.giveUp(on: startID)
        }
        startID = nil
    }
}
