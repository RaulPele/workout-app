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
                    HomeWrapper(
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
                    WorkoutTemplatesListWrapper(
                        workoutTemplateRepository: dependencyContainer.workoutTemplateRepository,
                        statsService: dependencyContainer.workoutStatsService,
                        phoneWorkout: phoneWorkout,
                        navigationManager: workoutTemplatesNavigationManager
                    )
                }
            }

            Tab(TabBarItem.exercises.title, systemImage: TabBarItem.exercises.systemImage, value: .exercises) {
                NavigationStack(path: $exercisesNavigationManager.path) {
                    ExerciseLibraryWrapper(
                        libraryRepository: dependencyContainer.userExerciseLibraryRepository,
                        catalogRepository: dependencyContainer.exerciseCatalogRepository,
                        preferencesStore: dependencyContainer.workoutPreferencesStore,
                        statsService: dependencyContainer.workoutStatsService,
                        navigationManager: exercisesNavigationManager
                    )
                }
            }

            Tab(TabBarItem.progress.title, systemImage: TabBarItem.progress.systemImage, value: .progress) {
                NavigationStack(path: $progressNavigationManager.path) {
                    ProgressWrapper(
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

// MARK: - HomeWrapper
/// The Home tab's stack: Home at the root, which pushes the dragon's screen (the streak card).
private struct HomeWrapper: View {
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
                YourDragonWrapper(statsService: statsService, dragonRepository: dragonRepository)
            }
    }
}

// MARK: - YourDragonWrapper
/// The dragon's screen, pushed from Home.
private struct YourDragonWrapper: View {
    @State private var viewModel: YourDragonViewModel

    init(statsService: any WorkoutStatsServiceProtocol, dragonRepository: any DragonStateRepositoryProtocol) {
        self._viewModel = State(wrappedValue: YourDragonViewModel(
            statsService: statsService,
            dragonRepository: dragonRepository
        ))
    }

    var body: some View {
        YourDragonView(viewModel: viewModel)
    }
}

// MARK: - ProgressWrapper
/// The Progress tab's stack: Progress at the root, which pushes the Sessions list ("All sessions")
/// and Exercise detail (the insight card). Sessions pushes Session detail, whose exercise headers
/// push Exercise detail. Every destination of this stack is registered here, on its root, once.
private struct ProgressWrapper: View {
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
                SessionListWrapper(
                    workoutRepository: workoutRepository,
                    navigationManager: navigationManager,
                    transitionNamespace: transitionNamespace
                )
            }
            .navigationDestination(for: WorkoutRoute.self) { route in
                SessionDetailWrapper(
                    session: route.workout,
                    statsService: statsService,
                    heartRateProvider: heartRateProvider,
                    dragonRepository: dragonRepository,
                    workoutTemplateRepository: workoutTemplateRepository,
                    navigationManager: navigationManager
                )
                // A new session at the same place in the stack gets its own view model.
                .id(route.workout.id)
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

// MARK: - SessionDetailWrapper
/// Session detail, pushed from the Sessions list. It owns its view model, so the heart-rate read
/// and the stats subscription survive re-renders of the destination.
private struct SessionDetailWrapper: View {
    @State private var viewModel: SessionDetailViewModel

    init(
        session: WorkoutSession,
        statsService: any WorkoutStatsServiceProtocol,
        heartRateProvider: any HeartRateProvider,
        dragonRepository: any DragonStateRepositoryProtocol,
        workoutTemplateRepository: any WorkoutRepository,
        navigationManager: WorkoutSessionsNavigationManager
    ) {
        self._viewModel = State(wrappedValue: SessionDetailViewModel(
            session: session,
            statsService: statsService,
            heartRateProvider: heartRateProvider,
            dragonRepository: dragonRepository,
            workoutRepository: workoutTemplateRepository,
            navigationManager: navigationManager
        ))
    }

    var body: some View {
        SessionDetailView(viewModel: viewModel)
    }
}

// MARK: - WorkoutTemplatesListWrapper
private struct WorkoutTemplatesListWrapper: View {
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
                WorkoutTemplateDetailWrapper(
                    route: route,
                    workoutTemplateRepository: workoutTemplateRepository,
                    statsService: statsService,
                    phoneWorkout: phoneWorkout,
                    navigationManager: navigationManager
                )
                .navigationTransition(.zoom(sourceID: route.workoutId, in: transitionNamespace))
            }
    }
}

// MARK: - WorkoutTemplateDetailWrapper
private struct WorkoutTemplateDetailWrapper: View {
    @State private var viewModel: WorkoutTemplateDetailViewModel

    init(
        route: WorkoutTemplateDetailRoute,
        workoutTemplateRepository: any WorkoutRepository,
        statsService: any WorkoutStatsServiceProtocol,
        phoneWorkout: PhoneWorkoutPresenter,
        navigationManager: WorkoutTemplatesNavigationManager
    ) {
        self._viewModel = State(wrappedValue: WorkoutTemplateDetailViewModel(
            workoutId: route.workoutId,
            workoutRepository: workoutTemplateRepository,
            statsService: statsService,
            phoneWorkout: phoneWorkout,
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

    init(
        libraryRepository: any UserExerciseLibraryRepositoryProtocol,
        catalogRepository: any ExerciseCatalogRepositoryProtocol,
        preferencesStore: any WorkoutPreferencesStoreProtocol,
        statsService: any WorkoutStatsServiceProtocol,
        navigationManager: ExercisesNavigationManager
    ) {
        self._viewModel = State(initialValue: ExerciseLibraryViewModel(
            libraryRepository: libraryRepository,
            catalogRepository: catalogRepository,
            preferencesStore: preferencesStore,
            statsService: statsService,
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
