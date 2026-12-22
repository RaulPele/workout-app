//
//  ProfileSheet.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ProfileSheet
/// The Account screen in its own navigation stack, presented as a sheet by `ProfileButton`.
struct ProfileSheet: View {

    // MARK: - Properties
    @State private var viewModel: Profile.ContentView.ViewModel
    @State private var achievementsViewModel: AchievementsViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    // MARK: - Initializers
    init(
        authService: any AuthServiceProtocol,
        workoutRepository: any WorkoutSessionRepository,
        statsService: any WorkoutStatsServiceProtocol
    ) {
        self._viewModel = State(
            wrappedValue: Profile.ContentView.ViewModel(
                authService: authService,
                workoutRepository: workoutRepository
            )
        )
        self._achievementsViewModel = State(wrappedValue: AchievementsViewModel(statsService: statsService))
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            Profile.ContentView(viewModel: viewModel, achievementsViewModel: achievementsViewModel)
                .navigationTitle("Account")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                achievementsViewModel.refreshNow()
            }
        }
    }
}
