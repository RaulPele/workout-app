//
//  DeveloperScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperScreen
/// Builds the developer screen from the environment's dependencies when it's first shown, so the
/// Profile row that links here costs nothing until it's tapped.
struct DeveloperScreen: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer
    @State private var viewModel: DeveloperViewModel?

    // MARK: - Body
    var body: some View {
        Group {
            if let viewModel {
                DeveloperView(viewModel: viewModel)
            } else {
                Color.appBackground
                    .ignoresSafeArea()
            }
        }
        .navigationTitle("Developer")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard viewModel == nil else { return }
            viewModel = DeveloperViewModel(
                sessionRepository: dependencyContainer.workoutRepository,
                templateRepository: dependencyContainer.workoutTemplateRepository,
                libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                statsService: dependencyContainer.workoutStatsService,
                dragonRepository: dependencyContainer.dragonStateRepository
            )
        }
    }
}
#endif
