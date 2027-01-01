//
//  MainCoordinator.swift
//  WorkoutApp
//
//  Created by Raul Pele on 03.05.2023.
//

import Foundation
import SwiftUI

struct MainCoordinatorView: View {

    private let dependencyContainer: any DependencyContainerProtocol

    @State private var phoneWorkout: PhoneWorkoutPresenter
    @State private var selectedTab: TabBarItem = .home
    @State private var homeNavigationManager = HomeNavigationManager()
    @State private var workoutTemplatesNavigationManager = WorkoutTemplatesNavigationManager()
    @State private var exercisesNavigationManager = ExercisesNavigationManager()
    @State private var progressNavigationManager = WorkoutSessionsNavigationManager()

    init(dependencyContainer: any DependencyContainerProtocol) {
        self.dependencyContainer = dependencyContainer
        self._phoneWorkout = State(wrappedValue: PhoneWorkoutPresenter(
            workout: dependencyContainer.liveWorkout,
            statsService: dependencyContainer.workoutStatsService
        ))
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(TabBarItem.home.title, systemImage: TabBarItem.home.systemImage, value: .home) {
                NavigationStack(path: $homeNavigationManager.path) {
                    HomeTab(
                        statsService: dependencyContainer.workoutStatsService,
                        workoutTemplateRepository: dependencyContainer.workoutTemplateRepository,
                        dragonRepository: dependencyContainer.dragonStateRepository,
                        phoneWorkout: phoneWorkout,
                        navigationManager: homeNavigationManager
                    )
                }
            }

            Tab(TabBarItem.workouts.title, systemImage: TabBarItem.workouts.systemImage, value: .workouts) {
                NavigationStack(path: $workoutTemplatesNavigationManager.path) {
                    WorkoutTemplatesTab(
                        workoutTemplateRepository: dependencyContainer.workoutTemplateRepository,
                        statsService: dependencyContainer.workoutStatsService,
                        phoneWorkout: phoneWorkout,
                        navigationManager: workoutTemplatesNavigationManager
                    )
                }
            }

            Tab(TabBarItem.exercises.title, systemImage: TabBarItem.exercises.systemImage, value: .exercises) {
                NavigationStack(path: $exercisesNavigationManager.path) {
                    ExerciseLibraryView(viewModel: ExerciseLibraryViewModel(
                        libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                        statsService: dependencyContainer.workoutStatsService,
                        navigationManager: exercisesNavigationManager
                    ))
                    .exerciseDetailDestination()
                }
            }

            Tab(TabBarItem.progress.title, systemImage: TabBarItem.progress.systemImage, value: .progress) {
                NavigationStack(path: $progressNavigationManager.path) {
                    ProgressTab(
                        statsService: dependencyContainer.workoutStatsService,
                        workoutRepository: dependencyContainer.workoutRepository,
                        workoutTemplateRepository: dependencyContainer.workoutTemplateRepository,
                        heartRateProvider: dependencyContainer.heartRateProvider,
                        dragonRepository: dependencyContainer.dragonStateRepository,
                        navigationManager: progressNavigationManager
                    )
                }
            }
        }
        .tint(Color.accent)
        .modifier(PhoneWorkoutPresentation(presenter: phoneWorkout))
        .modifier(WorkoutCompletePresentation(
            statsService: dependencyContainer.workoutStatsService,
            dragonRepository: dependencyContainer.dragonStateRepository,
            workoutRepository: dependencyContainer.workoutTemplateRepository,
            onOpenSession: showSession
        ))
        .task {
            // Workouts an earlier launch finished but couldn't save, also without a Watch around.
            await dependencyContainer.workoutSessionInbox.drain()
        }
    }

    // MARK: - Private Methods
    /// Session detail on the Progress tab, in place of whatever was open there.
    private func showSession(_ session: WorkoutSession) {
        progressNavigationManager.showSession(session)
        selectedTab = .progress
    }
}

// MARK: - HomeTab
/// The root of the Home tab's stack: Home, which pushes the dragon's screen (the streak card). It owns
/// Home's view model and registers the stack's destinations.
private struct HomeTab: View {
    let statsService: any WorkoutStatsServiceProtocol
    let dragonRepository: any DragonStateRepositoryProtocol
    @State private var viewModel: HomeViewModel

    init(
        statsService: any WorkoutStatsServiceProtocol,
        workoutTemplateRepository: any WorkoutRepository,
        dragonRepository: any DragonStateRepositoryProtocol,
        phoneWorkout: PhoneWorkoutPresenter,
        navigationManager: HomeNavigationManager
    ) {
        self.statsService = statsService
        self.dragonRepository = dragonRepository
        self._viewModel = State(wrappedValue: HomeViewModel(
            statsService: statsService,
            workoutRepository: workoutTemplateRepository,
            dragonRepository: dragonRepository,
            phoneWorkout: phoneWorkout,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        HomeView(viewModel: viewModel)
            .navigationDestination(for: DragonRoute.self) { _ in
                YourDragonView(viewModel: YourDragonViewModel(
                    statsService: statsService,
                    dragonRepository: dragonRepository
                ))
            }
    }
}

// MARK: - ProgressTab
/// The root of the Progress tab's stack: Progress, which pushes the Sessions list ("All sessions")
/// and Exercise detail (the insight card). Sessions pushes Session detail, whose exercise headers
/// push Exercise detail. It owns Progress's view model, and every destination of this stack is
/// registered here, on its root, once.
private struct ProgressTab: View {
    let statsService: any WorkoutStatsServiceProtocol
    let workoutRepository: any WorkoutSessionRepository
    let workoutTemplateRepository: any WorkoutRepository
    let heartRateProvider: any HeartRateProvider
    let dragonRepository: any DragonStateRepositoryProtocol
    let navigationManager: WorkoutSessionsNavigationManager
    @State private var viewModel: ProgressOverviewViewModel
    @Namespace private var transitionNamespace

    init(
        statsService: any WorkoutStatsServiceProtocol,
        workoutRepository: any WorkoutSessionRepository,
        workoutTemplateRepository: any WorkoutRepository,
        heartRateProvider: any HeartRateProvider,
        dragonRepository: any DragonStateRepositoryProtocol,
        navigationManager: WorkoutSessionsNavigationManager
    ) {
        self.statsService = statsService
        self.workoutRepository = workoutRepository
        self.workoutTemplateRepository = workoutTemplateRepository
        self.heartRateProvider = heartRateProvider
        self.dragonRepository = dragonRepository
        self.navigationManager = navigationManager
        self._viewModel = State(wrappedValue: ProgressOverviewViewModel(
            statsService: statsService,
            dragonRepository: dragonRepository,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        ProgressOverviewView(viewModel: viewModel)
            .navigationDestination(for: SessionListRoute.self) { _ in
                HistoryView(
                    viewModel: HistoryViewModel(
                        workoutRepository: workoutRepository,
                        navigationManager: navigationManager
                    ),
                    transitionNamespace: transitionNamespace
                )
            }
            .navigationDestination(for: WorkoutRoute.self) { route in
                SessionDetailView(viewModel: SessionDetailViewModel(
                    session: route.workout,
                    statsService: statsService,
                    heartRateProvider: heartRateProvider,
                    dragonRepository: dragonRepository,
                    workoutRepository: workoutTemplateRepository,
                    navigationManager: navigationManager
                ))
                // A new session at the same place in the stack gets its own view model.
                .id(route.workout.id)
                .navigationTransition(.zoom(sourceID: route.workout.id, in: transitionNamespace))
            }
            .exerciseDetailDestination()
    }
}

// MARK: - WorkoutTemplatesTab
/// The root of the Workouts tab's stack: the templates list, whose cards zoom into Template detail.
/// It owns the list's view model and registers the stack's destinations.
private struct WorkoutTemplatesTab: View {
    let workoutTemplateRepository: any WorkoutRepository
    let statsService: any WorkoutStatsServiceProtocol
    let phoneWorkout: PhoneWorkoutPresenter
    let navigationManager: WorkoutTemplatesNavigationManager
    @State private var viewModel: WorkoutTemplatesList.ViewModel
    @Namespace private var transitionNamespace

    init(
        workoutTemplateRepository: any WorkoutRepository,
        statsService: any WorkoutStatsServiceProtocol,
        phoneWorkout: PhoneWorkoutPresenter,
        navigationManager: WorkoutTemplatesNavigationManager
    ) {
        self.workoutTemplateRepository = workoutTemplateRepository
        self.statsService = statsService
        self.phoneWorkout = phoneWorkout
        self.navigationManager = navigationManager
        self._viewModel = State(wrappedValue: WorkoutTemplatesList.ViewModel(
            workoutTemplateRepository: workoutTemplateRepository,
            statsService: statsService,
            phoneWorkout: phoneWorkout,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        WorkoutTemplatesList.ContentView(viewModel: viewModel, transitionNamespace: transitionNamespace)
            .navigationDestination(for: WorkoutTemplateDetailRoute.self) { route in
                WorkoutTemplateDetailView(viewModel: WorkoutTemplateDetailViewModel(
                    workoutId: route.workoutId,
                    workoutRepository: workoutTemplateRepository,
                    statsService: statsService,
                    phoneWorkout: phoneWorkout,
                    navigationManager: navigationManager
                ))
                .navigationTransition(.zoom(sourceID: route.workoutId, in: transitionNamespace))
            }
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
