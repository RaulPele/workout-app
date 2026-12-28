//
//  ActiveWorkoutViewModel.swift
//  WatchWorkoutApp Watch App
//

import Foundation

@MainActor @Observable
final class ActiveWorkoutViewModel {

    // MARK: - Properties
    let template: Workout
    let controls: ControlsViewModel
    let exerciseTracking: ExerciseTrackingViewModel
    let metrics: MetricsViewModel
    private let workoutManager: WorkoutManager

    // MARK: - Computed Properties
    var isRunning: Bool {
        workoutManager.running
    }

    var startErrorMessage: String? {
        guard case .failedToStart(let message) = workoutManager.lifecycle else { return nil }
        return message
    }

    // MARK: - Initializers
    init(template: Workout, workoutManager: WorkoutManager, workoutLibrary: WorkoutLibrary) {
        self.template = template
        self.workoutManager = workoutManager
        self.controls = ControlsViewModel(workoutManager: workoutManager)
        self.exerciseTracking = ExerciseTrackingViewModel(
            workoutManager: workoutManager,
            workoutLibrary: workoutLibrary
        )
        self.metrics = MetricsViewModel(workoutManager: workoutManager)
    }

    // MARK: - Public Methods
    /// Starts (or retries starting) the workout; a no-op once it is running.
    func start() async {
        await workoutManager.startWorkout(template: template)
    }

    func cancelStart() {
        workoutManager.discardWorkout()
    }
}
