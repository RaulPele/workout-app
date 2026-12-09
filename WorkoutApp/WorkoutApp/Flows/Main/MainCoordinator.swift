//
//  MainCoordinator.swift
//  WorkoutApp
//
//  Created by Raul Pele on 03.05.2023.
//

import Foundation
import SwiftUI

struct MainCoordinatorView: View {

    @Environment(\.dependencyContainer) private var dependencyContainer

    @State private var selectedTab: TabBarItem = .home
    @State private var homeNavigationManager = HomeNavigationManager()
    @State private var workoutTemplatesNavigationManager = WorkoutTemplatesNavigationManager()
    @State private var exercisesNavigationManager = ExercisesNavigationManager()
    @State private var progressNavigationManager = WorkoutSessionsNavigationManager()

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(TabBarItem.home.title, systemImage: TabBarItem.home.systemImage, value: .home) {
                NavigationStack(path: $homeNavigationManager.path) {
                    HomeWrapper(
                        statsService: dependencyContainer.workoutStatsService,
                        workoutTemplateRepository: dependencyContainer.workoutTemplateRepository
                    )
                }
            }

            Tab(TabBarItem.workouts.title, systemImage: TabBarItem.workouts.systemImage, value: .workouts) {
                NavigationStack(path: $workoutTemplatesNavigationManager.path) {
                    WorkoutTemplatesListWrapper(
                        workoutTemplateRepository: dependencyContainer.workoutTemplateRepository,
                        navigationManager: workoutTemplatesNavigationManager
                    )
                }
            }

            Tab(TabBarItem.exercises.title, systemImage: TabBarItem.exercises.systemImage, value: .exercises) {
                NavigationStack(path: $exercisesNavigationManager.path) {
                    ExerciseLibraryWrapper(
                        libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                        navigationManager: exercisesNavigationManager
                    )
                }
            }

            Tab(TabBarItem.progress.title, systemImage: TabBarItem.progress.systemImage, value: .progress) {
                NavigationStack(path: $progressNavigationManager.path) {
                    ProgressWrapper(
                        statsService: dependencyContainer.workoutStatsService,
                        workoutRepository: dependencyContainer.workoutRepository,
                        navigationManager: progressNavigationManager
                    )
                }
            }
        }
        .tint(Color.accent)
    }
}

// MARK: - HomeWrapper
/// The Home tab's stack root. Nothing pushes from it yet.
private struct HomeWrapper: View {
    @State private var viewModel: HomeViewModel

    init(statsService: any WorkoutStatsServiceProtocol, workoutTemplateRepository: any WorkoutRepository) {
        self._viewModel = State(wrappedValue: HomeViewModel(
            statsService: statsService,
            workoutRepository: workoutTemplateRepository
        ))
    }

    var body: some View {
        HomeView(viewModel: viewModel)
    }
}

// MARK: - ProgressWrapper
/// The Progress tab's stack: Progress at the root, which pushes the Sessions list ("All sessions")
/// and Exercise detail (the insight card). Sessions pushes Session detail. Every destination of
/// this stack is registered here, on its root, once.
private struct ProgressWrapper: View {
    let workoutRepository: any WorkoutSessionRepository
    let navigationManager: WorkoutSessionsNavigationManager
    @State private var viewModel: ProgressOverviewViewModel
    @Namespace private var transitionNamespace

    init(
        statsService: any WorkoutStatsServiceProtocol,
        workoutRepository: any WorkoutSessionRepository,
        navigationManager: WorkoutSessionsNavigationManager
    ) {
        self.workoutRepository = workoutRepository
        self.navigationManager = navigationManager
        self._viewModel = State(wrappedValue: ProgressOverviewViewModel(
            statsService: statsService,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        ProgressOverviewView(viewModel: viewModel)
            .navigationDestination(for: SessionListRoute.self) { _ in
                SessionListWrapper(
                    workoutRepository: workoutRepository,
                    navigationManager: navigationManager,
                    transitionNamespace: transitionNamespace
                )
            }
            .navigationDestination(for: WorkoutRoute.self) { route in
                SessionDetailView(viewModel: SessionDetailViewModel(session: route.workout))
                    .navigationTransition(.zoom(sourceID: route.workout.id, in: transitionNamespace))
            }
            .exerciseDetailDestination()
    }
}

// MARK: - SessionListWrapper
/// The Sessions list (`HistoryView`), pushed from Progress. Its rows zoom into Session detail
/// through the stack root's namespace.
private struct SessionListWrapper: View {
    let transitionNamespace: Namespace.ID
    @State private var viewModel: HistoryViewModel

    init(
        workoutRepository: any WorkoutSessionRepository,
        navigationManager: WorkoutSessionsNavigationManager,
        transitionNamespace: Namespace.ID
    ) {
        self.transitionNamespace = transitionNamespace
        self._viewModel = State(wrappedValue: HistoryViewModel(
            workoutRepository: workoutRepository,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        HistoryView(viewModel: viewModel, transitionNamespace: transitionNamespace)
    }
}

// MARK: - WorkoutTemplatesListWrapper
private struct WorkoutTemplatesListWrapper: View {
    let workoutTemplateRepository: any WorkoutRepository
    let navigationManager: WorkoutTemplatesNavigationManager
    @State private var viewModel: WorkoutTemplatesList.ViewModel
    @Namespace private var transitionNamespace

    init(workoutTemplateRepository: any WorkoutRepository, navigationManager: WorkoutTemplatesNavigationManager) {
        self.workoutTemplateRepository = workoutTemplateRepository
        self.navigationManager = navigationManager
        self._viewModel = State(wrappedValue: WorkoutTemplatesList.ViewModel(
            workoutTemplateRepository: workoutTemplateRepository,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        WorkoutTemplatesList.ContentView(viewModel: viewModel, transitionNamespace: transitionNamespace)
            .navigationDestination(for: WorkoutTemplateDetailRoute.self) { route in
                WorkoutTemplateDetailWrapper(
                    route: route,
                    workoutTemplateRepository: workoutTemplateRepository,
                    navigationManager: navigationManager
                )
                .navigationTransition(.zoom(sourceID: route.workoutId, in: transitionNamespace))
            }
    }
}

// MARK: - WorkoutTemplateDetailWrapper
private struct WorkoutTemplateDetailWrapper: View {
    @State private var viewModel: WorkoutTemplateDetailViewModel

    init(route: WorkoutTemplateDetailRoute, workoutTemplateRepository: any WorkoutRepository, navigationManager: WorkoutTemplatesNavigationManager) {
        self._viewModel = State(wrappedValue: WorkoutTemplateDetailViewModel(
            workoutId: route.workoutId,
            workoutRepository: workoutTemplateRepository,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        WorkoutTemplateDetailView(viewModel: viewModel)
    }
}

// MARK: - ExerciseLibraryWrapper
private struct ExerciseLibraryWrapper: View {
    @State private var viewModel: ExerciseLibraryViewModel

    init(libraryRepository: any UserExerciseLibraryRepositoryProtocol, navigationManager: ExercisesNavigationManager) {
        self._viewModel = State(initialValue: ExerciseLibraryViewModel(
            libraryRepository: libraryRepository,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        ExerciseLibraryView(viewModel: viewModel)
            .exerciseDetailDestination()
    }
}

// MARK: - TabBarItem
enum TabBarItem: String, CaseIterable, Hashable {
    case home
    case workouts
    case exercises
    case progress

    var title: String {
        switch self {
        case .home: "Home"
        case .workouts: "Workouts"
        case .exercises: "Exercises"
        case .progress: "Progress"
        }
    }

    var systemImage: String {
        switch self {
        case .home: "house"
        case .workouts: "dumbbell"
        case .exercises: "figure.strengthtraining.traditional"
        case .progress: "chart.xyaxis.line"
        }
    }
}
