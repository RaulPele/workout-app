//
//  ProfileViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 17.05.2026.
//

import AuthenticationServices
import Combine
import Foundation
import SwiftUI

extension Profile.ContentView {

    @MainActor
    @Observable
    final class ViewModel {

        // MARK: - Properties
        /// What the account buttons are busy with, if anything.
        var activity: AccountActivity?
        var errorMessage: String?
        /// Every session on this iPhone; `nil` until the first load, so the totals show dashes
        /// rather than zeros while they're unknown.
        private(set) var sessions: [WorkoutSession]?

        private(set) var currentUser: AuthUser?

        @ObservationIgnored private let authService: any AuthServiceProtocol
        @ObservationIgnored private let workoutRepository: any WorkoutSessionRepository
        @ObservationIgnored private var accountTask: Task<Void, Never>?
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
            self.currentUser = authService.currentUser
            subscribeToAuthState()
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

        // MARK: - Account
        func prepareSignIn(_ request: ASAuthorizationAppleIDRequest) {
            authService.prepareAppleSignInRequest(request)
        }

        func completeSignIn(_ result: Result<ASAuthorization, Error>) {
            perform(.signingIn, failureMessage: "We couldn't sign you in. Please try again.") { [authService] in
                try await authService.completeAppleSignIn(result)
            }
        }

        func signOut() {
            perform(.signingOut, failureMessage: "We couldn't sign you out. Please try again.") { [authService] in
                try await authService.signOut()
            }
        }

        /// Asks Apple to confirm it's the same person, then deletes the account. Workouts stay.
        /// - Parameter askApple: Shows Apple's sheet for the request. Only a view can.
        func deleteAccount(askApple: @escaping (ASAuthorizationAppleIDRequest) async throws -> ASAuthorizationResult) {
            perform(.deleting, failureMessage: "We couldn't delete your account. Please try again.") { [authService] in
                let request = ASAuthorizationAppleIDProvider().createRequest()
                authService.prepareAppleSignInRequest(request)
                guard case .appleID(let credential) = try await askApple(request) else {
                    throw AuthError.invalidCredential
                }
                try await authService.deleteAccount(confirmedBy: credential)
            }
        }

        // MARK: - Private Methods
        /// Runs one account action at a time. Closing Apple's sheet isn't an error.
        private func perform(
            _ activity: AccountActivity,
            failureMessage: String,
            action: @escaping () async throws -> Void
        ) {
            guard self.activity == nil else { return }
            self.activity = activity

            accountTask = Task { [weak self] in
                defer { self?.activity = nil }
                do {
                    try await action()
                } catch {
                    if (error as? ASAuthorizationError)?.code == .canceled { return }
                    self?.logger.error("\(failureMessage) \(error.localizedDescription)")
                    self?.errorMessage = failureMessage
                }
            }
        }

        private func subscribeToAuthState() {
            authService.authStatePublisher
                .receive(on: RunLoop.main)
                .sink { [weak self] state in
                    switch state {
                    case .loading: break
                    case .signedOut: self?.currentUser = nil
                    case .signedIn(let user): self?.currentUser = user
                    }
                }
                .store(in: &cancellables)
        }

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
