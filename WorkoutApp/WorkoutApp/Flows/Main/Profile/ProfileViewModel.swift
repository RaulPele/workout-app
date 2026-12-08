//
//  ProfileViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 17.05.2026.
//

import Combine
import Foundation

extension Profile.ContentView {

    @MainActor
    @Observable
    final class ViewModel {

        // MARK: - Properties
        var isLoading = false
        var errorMessage: String?
        /// Every session on this iPhone; `nil` until the first load, so the totals show dashes
        /// rather than zeros while they're unknown.
        private(set) var sessions: [WorkoutSession]?

        var currentUser: AuthUser? { authService.currentUser }

        @ObservationIgnored private let authService: any AuthServiceProtocol
        @ObservationIgnored private let workoutRepository: any WorkoutSessionRepository
        @ObservationIgnored private var signOutTask: Task<Void, Never>?
        @ObservationIgnored private var cancellables = Set<AnyCancellable>()
        private let logger = CustomLogger(
            subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
            category: "ProfileViewModel"
        )

        // MARK: - Computed Properties
        var header: ProfileHeader {
            ProfileHeader(user: currentUser)
        }

        /// Workouts, training time and volume over every session on this iPhone: dashes until
        /// they've loaded, zeros when there are no sessions yet.
        var allTimeStats: [StatItem] {
            guard let sessions else {
                return [
                    StatItem(label: "Workouts", value: nil),
                    StatItem(label: "Training time", value: nil),
                    StatItem(label: "Volume", value: nil)
                ]
            }

            let durations = sessions.compactMap(\.resolvedDuration)
            // A dash only when there are sessions but none of them has a duration.
            let trainingTime = sessions.isEmpty || !durations.isEmpty
                ? durations.reduce(0, +).durationCompactFormatted
                : nil
            let volume = sessions.reduce(0) { $0 + $1.volume }

            return [
                StatItem(label: "Workouts", value: sessions.count.formatted()),
                StatItem(label: "Training time", value: trainingTime),
                StatItem(label: "Volume", value: volume.volumeCompactFormatted)
            ]
        }

        // MARK: - Initializers
        init(authService: any AuthServiceProtocol, workoutRepository: any WorkoutSessionRepository) {
            self.authService = authService
            self.workoutRepository = workoutRepository
            subscribeToSessions()
        }

        // MARK: - Sessions
        /// Reads the sessions stored on this iPhone. It doesn't talk to the watch.
        func loadSessions() async {
            do {
                try await workoutRepository.loadData()
            } catch {
                logger.error("Loading sessions for the all-time totals failed: \(error.localizedDescription)")
            }
        }

        // MARK: - Sign Out
        func signOut() {
            signOutTask?.cancel()
            isLoading = true

            signOutTask = Task { @MainActor [weak self] in
                guard let self else { return }
                defer { self.isLoading = false }

                do {
                    try await self.authService.signOut()
                } catch {
                    self.logger.error("Sign-out failed: \(error.localizedDescription)")
                    self.errorMessage = "We couldn't sign you out. Please try again."
                }
            }
        }

        // MARK: - Private Methods
        private func subscribeToSessions() {
            workoutRepository.entitiesPublisher
                // The repository starts with an empty placeholder before anything has loaded;
                // skip it so the totals don't show zeros for a moment.
                .dropFirst()
                .receive(on: RunLoop.main)
                .sink { [weak self] sessions in
                    self?.sessions = sessions
                }
                .store(in: &cancellables)
        }
    }
}
