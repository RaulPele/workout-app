//
//  HistoryViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Combine
import Foundation
import Observation

// MARK: - HistoryViewModel
@MainActor
@Observable
final class HistoryViewModel {

    // MARK: - Properties
    var loadErrorMessage: String?
    /// The workout the list is filtered to, by name; `nil` shows every session.
    var selectedWorkoutName: String?
    private(set) var sessions: [WorkoutSession] = []
    private(set) var hasLoaded = false

    @ObservationIgnored private let workoutRepository: any WorkoutSessionRepository
    @ObservationIgnored weak var navigationManager: WorkoutSessionsNavigationManager?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    /// Weeks of sessions, newest first, for the selected workout.
    var sections: [SessionSection] {
        guard let selectedWorkoutName else {
            return SessionSection.grouped(sessions)
        }
        return SessionSection.grouped(sessions.filter { $0.workoutTemplate.name == selectedWorkoutName })
    }

    /// Names of the workouts done so far, for the filter chips, in alphabetical order.
    var workoutNames: [String] {
        Set(sessions.map(\.workoutTemplate.name))
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// The filter only helps once there's more than one workout to tell apart.
    var showsWorkoutFilter: Bool {
        workoutNames.count > 1
    }

    var isEmpty: Bool {
        hasLoaded && sessions.isEmpty && loadErrorMessage == nil
    }

    var showsLoadError: Bool {
        sessions.isEmpty && loadErrorMessage != nil
    }

    // MARK: - Initializers
    init(workoutRepository: any WorkoutSessionRepository, navigationManager: WorkoutSessionsNavigationManager) {
        self.workoutRepository = workoutRepository
        self.navigationManager = navigationManager
        subscribeToSessions()
    }

    // MARK: - Public Methods
    func load() async {
        do {
            try await workoutRepository.loadData()
            loadErrorMessage = nil
        } catch {
            loadErrorMessage = "Your sessions couldn't be loaded."
        }
        hasLoaded = true
    }

    func handleSessionTapped(_ session: WorkoutSession) {
        navigationManager?.push(WorkoutRoute(workout: session))
    }

    // MARK: - Private Methods
    private func subscribeToSessions() {
        workoutRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] sessions in
                self?.update(sessions)
            }
            .store(in: &cancellables)
    }

    private func update(_ sessions: [WorkoutSession]) {
        self.sessions = sessions
        // Drop a filter whose workout no longer has any sessions, so the list never goes blank.
        if let selectedWorkoutName, !sessions.contains(where: { $0.workoutTemplate.name == selectedWorkoutName }) {
            self.selectedWorkoutName = nil
        }
    }
}
