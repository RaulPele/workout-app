//
//  ProfileView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 17.05.2026.
//

import SwiftUI

enum Profile {

    struct ContentView: View {

        // MARK: - Properties
        let viewModel: ViewModel
        let achievementsViewModel: AchievementsViewModel
        @State private var isConfirmingSignOut = false

        // MARK: - Body
        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ProfileHeaderView(header: viewModel.header)
                        .padding(.top, 2)

                    ProfileAllTimeCardView(stats: viewModel.allTimeStats)
                        .padding(.top, 4)

                    AchievementsCardView(viewModel: achievementsViewModel)

                    Buttons.Filled(
                        title: "Sign out",
                        backgroundColor: .surface,
                        foregroundColor: .danger,
                        borderColor: .border,
                        cornerRadius: CardStyle.compactCornerRadius,
                        isLoading: viewModel.isLoading
                    ) {
                        isConfirmingSignOut = true
                    }

                    #if DEBUG
                    DeveloperProfileRow()
                        .padding(.top, 10)
                    #endif
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .background(Color.appBackground)
            .task {
                await viewModel.loadSessions()
            }
            .alert(
                "Sign out of \(Constants.appName)?",
                isPresented: $isConfirmingSignOut
            ) {
                Button("Sign out", role: .destructive) { viewModel.signOut() }
                Button("Cancel", role: .cancel) {}
            }
            .alert(
                "Sign-Out Failed",
                isPresented: errorAlertBinding,
                actions: { Button("OK") { viewModel.errorMessage = nil } },
                message: { Text(viewModel.errorMessage ?? "") }
            )
        }

        // MARK: - Helpers
        private var errorAlertBinding: Binding<Bool> {
            Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        }
    }
}

// MARK: - Previews
#Preview("Signed In") {
    Profile.ContentView(
        viewModel: .init(
            authService: MockAuthService(
                initialState: .signedIn(
                    AuthUser(uid: "u_1", email: "raul@example.com", displayName: "Raul Pele")
                )
            ),
            workoutRepository: MockedWorkoutSessionRepository()
        ),
        achievementsViewModel: AchievementsViewModel(statsService: MockedWorkoutStatsService())
    )
}

#Preview("Email only, no sessions") {
    Profile.ContentView(
        viewModel: .init(
            authService: MockAuthService(
                initialState: .signedIn(
                    AuthUser(uid: "u_2", email: "raul@example.com", displayName: nil)
                )
            ),
            workoutRepository: MockedWorkoutSessionRepository(sessions: [])
        ),
        achievementsViewModel: AchievementsViewModel(statsService: MockedWorkoutStatsService(sessions: []))
    )
}

#Preview("Loading") {
    let viewModel = Profile.ContentView.ViewModel(
        authService: MockAuthService(
            initialState: .signedIn(
                AuthUser(uid: "u_3", email: "raul@example.com", displayName: "Raul Pele")
            )
        ),
        workoutRepository: MockedWorkoutSessionRepository()
    )
    viewModel.isLoading = true
    return Profile.ContentView(
        viewModel: viewModel,
        achievementsViewModel: AchievementsViewModel(statsService: MockedWorkoutStatsService())
    )
}

#Preview("Error") {
    let viewModel = Profile.ContentView.ViewModel(
        authService: MockAuthService(
            initialState: .signedIn(
                AuthUser(uid: "u_4", email: "raul@example.com", displayName: "Raul Pele")
            )
        ),
        workoutRepository: MockedWorkoutSessionRepository()
    )
    viewModel.errorMessage = "Something went wrong. Please try again."
    return Profile.ContentView(
        viewModel: viewModel,
        achievementsViewModel: AchievementsViewModel(statsService: MockedWorkoutStatsService())
    )
}
