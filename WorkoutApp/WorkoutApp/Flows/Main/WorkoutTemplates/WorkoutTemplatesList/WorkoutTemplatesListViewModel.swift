//
//  WorkoutTemplatesListViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.05.2023.
//

import Combine
import SwiftUI

extension WorkoutTemplatesList {

    @MainActor
    @Observable
    class ViewModel {

        // MARK: - Editor
        enum Editor: Identifiable {
            case create
            /// Suggest a Workout, which ends in the editor.
            case suggest
            case edit(Workout)

            var id: String {
                switch self {
                case .create: "create"
                case .suggest: "suggest"
                case .edit(let workout): "edit-\(workout.id)"
                }
            }

            var workout: Workout? {
                if case .edit(let workout) = self { return workout }
                return nil
            }
        }

        // MARK: - Properties
        var workouts = [Workout]()
        var activeEditor: Editor?
        var pendingDeletion: Workout?
        var errorMessage: String?
        /// Goes up with each deletion, for its haptic.
        private(set) var deletionCount = 0
        private(set) var hasLoaded = false
        /// When each workout was last done, by workout id: "Today", "Fri 4 Dec", "Not done yet".
        /// Empty until the sessions have loaded, so no card claims "Not done yet" too early.
        private(set) var lastDoneLabels: [UUID: LastDoneLabel] = [:]

        @ObservationIgnored private let workoutTemplateRepository: any WorkoutRepository
        @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
        @ObservationIgnored private let phoneWorkout: PhoneWorkoutPresenter
        @ObservationIgnored private var stats: WorkoutStats?
        @ObservationIgnored weak var navigationManager: WorkoutTemplatesNavigationManager?
        @ObservationIgnored private var cancellables = Set<AnyCancellable>()

        /// Not while a workout is running: that one is in the bar above the tabs.
        var canStart: Bool {
            !phoneWorkout.hasWorkout
        }

        var isEmpty: Bool {
            hasLoaded && workouts.isEmpty
        }

        /// The line under the title. It says what happens to workouts, not whether a sync finished:
        /// the app doesn't know that. `nil` while there are no workouts.
        var watchSubtitle: String? {
            switch workouts.count {
            case 0: nil
            case 1: "Syncs to your Apple Watch"
            default: "All \(workouts.count) sync to your Apple Watch"
            }
        }

        // MARK: - Initializers
        init(workoutTemplateRepository: any WorkoutRepository,
             statsService: any WorkoutStatsServiceProtocol,
             phoneWorkout: PhoneWorkoutPresenter,
             navigationManager: WorkoutTemplatesNavigationManager) {
            self.workoutTemplateRepository = workoutTemplateRepository
            self.statsService = statsService
            self.phoneWorkout = phoneWorkout
            self.navigationManager = navigationManager
            subscribeToWorkoutRepository()
            subscribeToStats()
        }

        // MARK: - Loading
        /// Loads the workouts, and the sessions if no other tab has yet (a local read; nothing
        /// syncs). Brings "Today" up to date on every appearance.
        func load() async {
            refreshNow()
            do {
                try await workoutTemplateRepository.loadData()
            } catch {
                errorMessage = "Your workouts couldn't be loaded. Pull to try again."
            }
            hasLoaded = true

            if stats == nil {
                // Without sessions the cards just show no date, so a failure here stays quiet.
                try? await statsService.loadData()
            }
        }

        /// Re-dates the cards as of now, e.g. when the app comes back the next morning.
        func refreshNow() {
            guard let stats else { return }
            apply(stats.updating(now: .now))
        }

        // MARK: - Event Handlers
        func handleAddButtonTapped() {
            activeEditor = .create
        }

        func handleSuggestTapped() {
            activeEditor = .suggest
        }

        /// Opens the new workout, where it can be started.
        func handleSuggestionSaved(_ workout: Workout) {
            activeEditor = nil
            navigationManager?.push(WorkoutTemplateDetailRoute(workoutId: workout.id))
        }

        func handleStartFreestyleTapped() {
            phoneWorkout.startFreestyle()
        }

        func handleTemplateTapped(_ template: Workout) {
            navigationManager?.push(WorkoutTemplateDetailRoute(workoutId: template.id))
        }

        func handleEditTapped(_ template: Workout) {
            activeEditor = .edit(template)
        }

        func handleDuplicateTapped(_ template: Workout) {
            let copy = template.duplicate(existingNames: workouts.map(\.name))
            Task {
                do {
                    try await workoutTemplateRepository.save(entity: copy)
                } catch {
                    errorMessage = "\(template.name) couldn't be duplicated. Try again."
                }
            }
        }

        func handleDeleteTapped(_ template: Workout) {
            pendingDeletion = template
        }

        func confirmDeletion() {
            guard let template = pendingDeletion else { return }
            pendingDeletion = nil
            Task {
                do {
                    try await workoutTemplateRepository.delete(entity: template)
                    deletionCount += 1
                } catch {
                    errorMessage = "\(template.name) couldn't be deleted. Try again."
                }
            }
        }

        // MARK: - Private Methods
        private func subscribeToWorkoutRepository() {
            workoutTemplateRepository
                .entitiesPublisher
                .receive(on: RunLoop.main)
                .sink { [weak self] workouts in
                    guard let self else { return }
                    // Labels first: a card inserted by the animated change below is built
                    // straight away, and must find its date already there.
                    updateLastDoneLabels(for: workouts)
                    withAnimation(.snappy) {
                        self.workouts = workouts
                    }
                }
                .store(in: &cancellables)
        }

        /// A finished session moves its workout's date to "Today" while the list is open.
        private func subscribeToStats() {
            statsService.statsPublisher
                .receive(on: RunLoop.main)
                .sink { [weak self] stats in
                    self?.apply(stats)
                }
                .store(in: &cancellables)
        }

        private func apply(_ stats: WorkoutStats) {
            self.stats = stats
            updateLastDoneLabels(for: workouts)
        }

        private func updateLastDoneLabels(for workouts: [Workout]) {
            guard let stats else { return }
            let updated = Dictionary(
                workouts.map { workout in
                    let label = LastDoneLabel(
                        date: stats.lastDone(templateID: workout.id),
                        now: stats.now,
                        calendar: stats.calendar
                    )
                    return (workout.id, label)
                },
                uniquingKeysWith: { first, _ in first }
            )
            if updated != lastDoneLabels {
                lastDoneLabels = updated
            }
        }
    }
}
