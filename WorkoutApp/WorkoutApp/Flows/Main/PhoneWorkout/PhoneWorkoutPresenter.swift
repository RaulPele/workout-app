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
@MainActor
@Observable
final class PhoneWorkoutPresenter {

    // MARK: - Properties
    /// The workout that's up, full screen.
    var presented: PhoneWorkoutViewModel?
    /// The workout that's running, on screen or in the bar above the tabs.
    private(set) var current: PhoneWorkoutViewModel?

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

    // MARK: - Initializers
    init(workout: any LiveWorkout, statsService: any WorkoutStatsServiceProtocol) {
        self.workout = workout
        self.statsService = statsService
        // The workout outlives the tabs, which go away when the user signs out.
        if let progress = workout.progress {
            current = makeViewModel(template: progress.template)
        }
    }

    // MARK: - Public Methods
    /// Starts the workout and opens it.
    func start(_ template: Workout) {
        guard current == nil else {
            open()
            return
        }
        current = makeViewModel(template: template)
        open()
        Task { await workout.startWorkout(template: template) }
    }

    func open() {
        presented = current
    }

    func lifecycleDidChange() {
        switch workout.lifecycle {
        case .finished, .idle:
            // Closing the full screen first keeps the workout on it while it slides away.
            if presented == nil {
                putAway()
            } else {
                presented = nil
            }
        case .starting, .failedToStart, .active, .saving, .saveFailed:
            break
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

    // MARK: - Private Methods
    private func putAway() {
        workout.dismissSummary()
        current = nil
    }

    private func makeViewModel(template: Workout) -> PhoneWorkoutViewModel {
        PhoneWorkoutViewModel(workout: workout, template: template, statsService: statsService) { [weak self] in
            self?.presented = nil
        }
    }
}
