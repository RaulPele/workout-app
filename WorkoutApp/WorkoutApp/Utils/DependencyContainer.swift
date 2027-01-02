//
//  DependencyContainer.swift
//  WorkoutApp
//
//  Created by Raul Pele on 19.04.2023.
//

import Foundation
import SwiftUI

// MARK: - Protocol
protocol DependencyContainerProtocol {
    var workoutRepository: any WorkoutSessionRepository { get }
    var healthKitManager: any HealthKitManagerProtocol { get }
    var watchCommunicator: any WatchCommunicatorProtocol { get }
    var exerciseRepository: any ExerciseRepositoryProtocol { get }
    var workoutTemplateRepository: any WorkoutRepository { get }
    // Kept registered for one-line flip-back via `FeatureFlags.useRemoteExerciseCatalog`.
    var exerciseDefinitionRepository: any ExerciseDefinitionRepositoryProtocol { get }
    var userExerciseLibraryRepository: any UserExerciseLibraryRepositoryProtocol { get }
    /// The exercises that come with the app.
    var exerciseCatalogRepository: any ExerciseCatalogRepositoryProtocol { get }
    var authService: any AuthServiceProtocol { get }
    /// Stats over `workoutRepository`'s sessions: totals, est. 1RM, PRs and more.
    var workoutStatsService: any WorkoutStatsServiceProtocol { get }
    /// Heart rate during a session, for Session detail's chart.
    var heartRateProvider: any HeartRateProvider { get }
    /// What the dragon wears, and the workouts he still has to celebrate.
    var dragonStateRepository: any DragonStateRepositoryProtocol { get }
    /// Takes every finished workout to `workoutRepository`, from the Watch or from this iPhone.
    var workoutSessionInbox: WorkoutSessionInbox { get }
    /// The workout running on this iPhone, one for the whole app.
    @MainActor var liveWorkout: any LiveWorkout { get }
    /// The workout running on the Watch, which this iPhone shows and can control.
    @MainActor var watchWorkout: WatchWorkout { get }
    /// Starts workouts on the Watch.
    @MainActor var watchWorkoutStarter: any WatchWorkoutStarting { get }
}

// MARK: - Live Implementation
struct DependencyContainer: DependencyContainerProtocol {

    let workoutRepository: any WorkoutSessionRepository
    let healthKitManager: any HealthKitManagerProtocol
    let watchCommunicator: any WatchCommunicatorProtocol
    let exerciseRepository: any ExerciseRepositoryProtocol
    let workoutTemplateRepository: any WorkoutRepository
    let exerciseDefinitionRepository: any ExerciseDefinitionRepositoryProtocol
    let userExerciseLibraryRepository: any UserExerciseLibraryRepositoryProtocol
    let exerciseCatalogRepository: any ExerciseCatalogRepositoryProtocol
    let authService: any AuthServiceProtocol
    let workoutStatsService: any WorkoutStatsServiceProtocol
    let heartRateProvider: any HeartRateProvider
    let dragonStateRepository: any DragonStateRepositoryProtocol
    let workoutSessionInbox: WorkoutSessionInbox
    let liveWorkout: any LiveWorkout
    let watchWorkout: WatchWorkout
    let watchWorkoutStarter: any WatchWorkoutStarting

    @MainActor
    static func live() -> DependencyContainer {
        let healthKitManager = HealthKitManager()
        let workoutRepository = WorkoutSessionAPIRepository()
        // Before anything can load sessions: it skips the repository's empty placeholder.
        let workoutStatsService = WorkoutStatsService(workoutRepository: workoutRepository)
        let exerciseRepository = ExerciseRepository()
        let workoutTemplateRepository = WorkoutLocalRepository()
        let dragonStateRepository = DragonStateRepository()
        let workoutSessionInbox = WorkoutSessionInbox(
            repository: workoutRepository,
            dragonRepository: dragonStateRepository
        )
        let watchWorkout = WatchWorkout()
        let watchCommunicator = WatchCommunicator(
            workoutRepository: workoutTemplateRepository,
            statsService: workoutStatsService,
            sessionInbox: workoutSessionInbox,
            onWorkoutEnded: { watchWorkout.workoutDidEnd(startedAt: $0) }
        )
        let liveWorkout = WorkoutManager(
            hapticPlayer: PhoneWorkoutHapticPlayer(),
            sessionDelivery: InboxSessionDelivery(inbox: workoutSessionInbox),
            restAlert: RestNotificationScheduler(),
            endOrder: .saveFirst
        )
        let apiClient = APIClient(baseURL: Constants.apiBaseURL)
        let exerciseDefinitionRepository = ExerciseDefinitionRepository(apiClient: apiClient)
        let userExerciseLibraryRepository = UserExerciseLibraryRepository()
        let authService = FirebaseAuthService()
        #if DEBUG
        // Sample sessions from the developer screen aren't in Apple Health: they get a generated curve.
        let heartRateProvider: any HeartRateProvider = SampleAwareHeartRateProvider(base: HealthKitHeartRateProvider())
        #else
        let heartRateProvider: any HeartRateProvider = HealthKitHeartRateProvider()
        #endif

        return DependencyContainer(
            workoutRepository: workoutRepository,
            healthKitManager: healthKitManager,
            watchCommunicator: watchCommunicator,
            exerciseRepository: exerciseRepository,
            workoutTemplateRepository: workoutTemplateRepository,
            exerciseDefinitionRepository: exerciseDefinitionRepository,
            userExerciseLibraryRepository: userExerciseLibraryRepository,
            exerciseCatalogRepository: ExerciseCatalogRepository(),
            authService: authService,
            workoutStatsService: workoutStatsService,
            heartRateProvider: heartRateProvider,
            dragonStateRepository: dragonStateRepository,
            workoutSessionInbox: workoutSessionInbox,
            liveWorkout: liveWorkout,
            watchWorkout: watchWorkout,
            watchWorkoutStarter: WatchWorkoutStarter(watchCommunicator: watchCommunicator, watchWorkout: watchWorkout)
        )
    }
}

// MARK: - Environment Key
private struct DependencyContainerKey: EnvironmentKey {
    static let defaultValue: any DependencyContainerProtocol = MockedDependencyContainer()
}

extension EnvironmentValues {
    var dependencyContainer: any DependencyContainerProtocol {
        get { self[DependencyContainerKey.self] }
        set { self[DependencyContainerKey.self] = newValue }
    }
}

// MARK: - Mocked Implementation
struct MockedDependencyContainer: DependencyContainerProtocol {
    let workoutRepository: any WorkoutSessionRepository
    let healthKitManager: any HealthKitManagerProtocol
    let watchCommunicator: any WatchCommunicatorProtocol
    let exerciseRepository: any ExerciseRepositoryProtocol
    let workoutTemplateRepository: any WorkoutRepository
    let exerciseDefinitionRepository: any ExerciseDefinitionRepositoryProtocol
    let userExerciseLibraryRepository: any UserExerciseLibraryRepositoryProtocol
    let exerciseCatalogRepository: any ExerciseCatalogRepositoryProtocol
    let authService: any AuthServiceProtocol
    let workoutStatsService: any WorkoutStatsServiceProtocol
    let heartRateProvider: any HeartRateProvider
    let dragonStateRepository: any DragonStateRepositoryProtocol
    let workoutSessionInbox: WorkoutSessionInbox

    /// A new, idle one each time: this container is also an environment default, made off the main actor.
    @MainActor var liveWorkout: any LiveWorkout { MockedLiveWorkout() }
    /// The same, and it doesn't listen for a Watch.
    @MainActor var watchWorkout: WatchWorkout { WatchWorkout() }
    /// Without a Watch.
    @MainActor var watchWorkoutStarter: any WatchWorkoutStarting { MockedWatchWorkoutStarter() }

    /// The sample history (12 weeks) and its Push, Pull and Leg Day workouts by default. Pass `[]`
    /// for a user with no sessions or no workouts.
    init(
        sessions: [WorkoutSession] = SampleHistory.preview.sessions,
        templates: [Workout] = SampleHistory.preview.templates
    ) {
        let workoutTemplateRepository = MockedWorkoutRepository(templates: templates)
        self.workoutRepository = MockedWorkoutSessionRepository(sessions: sessions.reversed())
        self.workoutTemplateRepository = workoutTemplateRepository
        self.exerciseRepository = MockedExerciseRepository()
        self.healthKitManager = MockedHealthKitManager()
        self.watchCommunicator = MockedWatchCommunicator()
        self.exerciseDefinitionRepository = MockedExerciseDefinitionRepository()
        self.userExerciseLibraryRepository = MockedUserExerciseLibraryRepository()
        self.exerciseCatalogRepository = MockedExerciseCatalogRepository()
        self.authService = MockAuthService()
        self.workoutStatsService = MockedWorkoutStatsService(sessions: sessions)
        self.heartRateProvider = MockedHeartRateProvider()
        self.dragonStateRepository = MockedDragonStateRepository()
        self.workoutSessionInbox = WorkoutSessionInbox(
            repository: workoutRepository,
            dragonRepository: dragonStateRepository,
            directory: .temporaryDirectory.appending(path: "MockedWorkoutSessions", directoryHint: .isDirectory)
        )
    }
}
