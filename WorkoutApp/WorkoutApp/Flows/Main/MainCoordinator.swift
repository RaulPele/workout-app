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

    @State private var selectedTab: TabBarItem = .workouts
    @State private var workoutTemplatesNavigationManager = WorkoutTemplatesNavigationManager()
    @State private var exercisesNavigationManager = ExercisesNavigationManager()
    @State private var historyNavigationManager = WorkoutSessionsNavigationManager()

    var body: some View {
        TabView(selection: $selectedTab) {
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

            Tab(TabBarItem.history.title, systemImage: TabBarItem.history.systemImage, value: .history) {
                NavigationStack(path: $historyNavigationManager.path) {
                    HistoryWrapper(
                        workoutRepository: dependencyContainer.workoutRepository,
                        navigationManager: historyNavigationManager
                    )
                }
            }
        }
        .tint(Color.accent)
    }
}

// MARK: - HistoryWrapper
private struct HistoryWrapper: View {
    @State private var viewModel: HistoryViewModel
    @Namespace private var transitionNamespace

    init(workoutRepository: any WorkoutSessionRepository, navigationManager: WorkoutSessionsNavigationManager) {
        self._viewModel = State(wrappedValue: HistoryViewModel(
            workoutRepository: workoutRepository,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        HistoryView(viewModel: viewModel, transitionNamespace: transitionNamespace)
            .navigationDestination(for: WorkoutRoute.self) { route in
                SessionDetailView(viewModel: SessionDetailViewModel(session: route.workout))
                    .navigationTransition(.zoom(sourceID: route.workout.id, in: transitionNamespace))
            }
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
    case workouts
    case exercises
    case history

    var title: String {
        switch self {
        case .workouts: "Workouts"
        case .exercises: "Exercises"
        case .history: "History"
        }
    }

    var systemImage: String {
        switch self {
        case .workouts: "dumbbell"
        case .exercises: "figure.strengthtraining.traditional"
        case .history: "clock.arrow.circlepath"
        }
    }
}
