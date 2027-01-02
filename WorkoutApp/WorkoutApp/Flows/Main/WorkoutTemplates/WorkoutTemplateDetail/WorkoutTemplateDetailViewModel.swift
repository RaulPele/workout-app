//
//  WorkoutTemplateDetailViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Combine
import Foundation
import Observation

// MARK: - WorkoutTemplateDetailViewModel
@MainActor
@Observable
final class WorkoutTemplateDetailViewModel {

    // MARK: - Properties
    var isEditorPresented = false
    var isConfirmingDeletion = false
    var errorMessage: String?
    /// Goes up with each deletion, for its haptic.
    private(set) var deletionCount = 0
    private(set) var workout: Workout?
    private(set) var hasLoaded = false
    /// "Volume per session". `nil` until the sessions have loaded.
    private(set) var volume: TemplateVolumeSummary?
    /// "Last 82.5 × 5" for each exercise that has been done, keyed the stats engine's way.
    private(set) var lastSets: [ExerciseKey: ExerciseLastSet] = [:]

    let workoutId: UUID

    @ObservationIgnored private var allWorkouts: [Workout] = []
    @ObservationIgnored private let workoutRepository: any WorkoutRepository
    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
    @ObservationIgnored private let phoneWorkout: PhoneWorkoutPresenter
    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored weak var navigationManager: WorkoutTemplatesNavigationManager?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    /// Not while another workout is running: that one is in the bar above the tabs.
    var canStart: Bool {
        !phoneWorkout.hasWorkout && workout?.exercises.isEmpty == false
    }

    var runsOnWatch: Bool {
        phoneWorkout.startsOnWatch
    }

    // MARK: - Initializers
    init(
        workoutId: UUID,
        workoutRepository: any WorkoutRepository,
        statsService: any WorkoutStatsServiceProtocol,
        phoneWorkout: PhoneWorkoutPresenter,
        navigationManager: WorkoutTemplatesNavigationManager
    ) {
        self.workoutId = workoutId
        self.workoutRepository = workoutRepository
        self.statsService = statsService
        self.phoneWorkout = phoneWorkout
        self.navigationManager = navigationManager
        subscribeToWorkouts()
        subscribeToStats()
    }

    // MARK: - Public Methods
    /// The best set from the last time this exercise was done, in any workout.
    func lastSet(for exercise: Exercise) -> ExerciseLastSet? {
        lastSets[exercise.key]
    }

    // MARK: - Event Handlers
    func handleStartTapped() {
        guard let workout else { return }
        phoneWorkout.start(workout)
    }

    func handleEditTapped() {
        isEditorPresented = true
    }

    func handleDuplicateTapped() {
        guard let workout else { return }
        let copy = workout.duplicate(existingNames: allWorkouts.map(\.name))
        Task {
            do {
                try await workoutRepository.save(entity: copy)
                navigationManager?.pop()
            } catch {
                errorMessage = "\(workout.name) couldn't be duplicated. Try again."
            }
        }
    }

    func handleDeleteTapped() {
        isConfirmingDeletion = true
    }

    func confirmDeletion() {
        guard let workout else { return }
        Task {
            do {
                try await workoutRepository.delete(entity: workout)
                deletionCount += 1
                navigationManager?.pop()
            } catch {
                errorMessage = "\(workout.name) couldn't be deleted. Try again."
            }
        }
    }

    // MARK: - Private Methods
    private func subscribeToWorkouts() {
        workoutRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] workouts in
                guard let self else { return }
                allWorkouts = workouts
                workout = workouts.first { $0.id == self.workoutId }
                hasLoaded = true
                updateStats()
            }
            .store(in: &cancellables)
    }

    /// A session that lands while the screen is open updates the card and the "Last" sets.
    private func subscribeToStats() {
        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.stats = stats
                self?.updateStats()
            }
            .store(in: &cancellables)
    }

    private func updateStats() {
        guard let stats else { return }

        let updatedVolume = TemplateVolumeSummary(
            sessions: stats.sessions(ofTemplateID: workoutId),
            now: stats.now,
            calendar: stats.calendar
        )
        if updatedVolume != volume {
            volume = updatedVolume
        }

        var updatedLastSets: [ExerciseKey: ExerciseLastSet] = [:]
        for exercise in workout?.exercises ?? [] {
            updatedLastSets[exercise.key] = ExerciseLastSet(history: stats.history(for: exercise.definition))
        }
        if updatedLastSets != lastSets {
            lastSets = updatedLastSets
        }
    }
}
