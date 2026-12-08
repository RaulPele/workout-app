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
    @Environment(\.dismiss) private var dismiss

    // MARK: - Initializers
    init(authService: any AuthServiceProtocol, workoutRepository: any WorkoutSessionRepository) {
        self._viewModel = State(
            wrappedValue: Profile.ContentView.ViewModel(
                authService: authService,
                workoutRepository: workoutRepository
            )
        )
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            Profile.ContentView(viewModel: viewModel)
                .navigationTitle("Account")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}
