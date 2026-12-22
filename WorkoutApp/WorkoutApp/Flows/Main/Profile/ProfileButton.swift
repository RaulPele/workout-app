//
//  ProfileButton.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ProfileButton
/// The Account button in the Workouts header. Profile isn't a tab in v1; it opens as a sheet.
/// Style it where it's placed, e.g. `.buttonStyle(.icon(.secondary))`.
struct ProfileButton: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer
    @State private var isPresented = false

    // MARK: - Body
    var body: some View {
        Button("Account", systemImage: "person") {
            isPresented = true
        }
        .sheet(isPresented: $isPresented) {
            ProfileSheet(
                authService: dependencyContainer.authService,
                workoutRepository: dependencyContainer.workoutRepository,
                statsService: dependencyContainer.workoutStatsService
            )
        }
        .holdsWorkoutComplete(while: isPresented)
    }
}

// MARK: - Previews
#Preview {
    ProfileButton()
        .buttonStyle(.icon(.secondary))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
}
