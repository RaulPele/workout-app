//
//  SessionDetailViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Combine
import Foundation
import Observation

// MARK: - SessionDetailViewModel
/// One session: its totals, its heart rate from Apple Health, and each exercise's sets with
/// est. 1RMs and PR badges from the stats engine. Each exercise's header opens Exercise detail,
/// Share makes a card of the session, and Save as workout makes a workout of it when there's none.
@MainActor
@Observable
final class SessionDetailViewModel {

    // MARK: - Properties
    let session: WorkoutSession

    /// Every exercise, in order, always expanded. PR badges appear once the stats arrive.
    private(set) var exercises: [SessionExerciseItem]
    private(set) var heartRate: SessionHeartRate = .loading
    /// The share screen, while it's open.
    var share: ShareWorkoutViewModel?
    /// For a freestyle session, and one whose workout was deleted.
    let saveAsWorkout: SaveAsWorkoutViewModel?
    /// The plan in the workout editor, while it's open.
    var editedPlan: Workout?

    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
    @ObservationIgnored private let heartRateProvider: any HeartRateProvider
    @ObservationIgnored private var latestStats: WorkoutStats?
    @ObservationIgnored private var outfit = DragonOutfit()
    @ObservationIgnored private weak var navigationManager: WorkoutSessionsNavigationManager?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var title: String {
        session.workoutTemplate.name
    }

    /// "Sunday 6 December · 18:02–18:56"
    var dateText: String? {
        guard let start = session.startDate else { return nil }
        let day = start.formatted(.dateTime.weekday(.wide).day().month(.wide))
        guard let end = session.endDate else {
            return "\(day) · \(start.formatted(date: .omitted, time: .shortened))"
        }
        return "\(day) · \((start..<max(start, end)).formatted(.interval.hour().minute()))"
    }

    /// Duration, sets and volume, then the two HealthKit totals.
    var stats: [StatItem] {
        [
            StatItem(label: "Duration", value: session.resolvedDuration?.clockFormatted),
            StatItem(label: "Sets", value: session.setsText),
            StatItem(label: "Volume", value: session.volume > 0 ? session.volume.volumeFormatted : nil),
            StatItem(label: "Avg heart rate", value: Self.healthValue(session.averageHeartRate).map { "\($0) bpm" }),
            StatItem(label: "Active calories", value: Self.healthValue(session.activeCalories).map { "\($0) kcal" })
        ]
    }

    /// Whether there's anything to put on a card.
    var showsShare: Bool {
        session.isShareable
    }

    // MARK: - Initializers
    init(
        session: WorkoutSession,
        statsService: any WorkoutStatsServiceProtocol,
        heartRateProvider: any HeartRateProvider,
        dragonRepository: any DragonStateRepositoryProtocol,
        workoutRepository: any WorkoutRepository,
        navigationManager: WorkoutSessionsNavigationManager? = nil
    ) {
        self.session = session
        self.statsService = statsService
        self.heartRateProvider = heartRateProvider
        self.navigationManager = navigationManager
        self.saveAsWorkout = SaveAsWorkoutViewModel(session: session, workoutRepository: workoutRepository)
        self.exercises = Self.exercises(in: session, stats: nil)
        subscribeToStats()
        subscribeToOutfit(in: dragonRepository)
    }

    // MARK: - Public Methods
    /// Reads the session's heart rate from Apple Health, once. Read-only, with the access the
    /// app already has; nothing is asked for. No samples, or a failed read, hides the card.
    func loadHeartRate() async {
        guard heartRate == .loading else { return }
        do {
            let samples = try await heartRateProvider.heartRate(for: session)
            heartRate = SessionHeartRateChart(samples: samples, session: session).map { .chart($0) } ?? .unavailable
        } catch {
            // Leaving the screen cancels the read; try again when it's back rather than give up.
            guard !Task.isCancelled else { return }
            heartRate = .unavailable
        }
    }

    /// Opens the exercise's progress, in this stack.
    func handleExerciseTapped(_ item: SessionExerciseItem) {
        navigationManager?.push(ExerciseDetailRoute(definition: item.definition))
    }

    /// Does nothing until the stats arrive, just after the screen: the card needs them.
    func handleShareTapped() {
        guard let latestStats, let card = ShareCardContent(session: session, stats: latestStats, outfit: outfit) else { return }
        share = ShareWorkoutViewModel(content: card) { [weak self] in
            self?.share = nil
        }
    }

    func handleSaveAsWorkoutTapped() {
        editedPlan = saveAsWorkout?.plan
    }

    // MARK: - Private Methods
    private func subscribeToOutfit(in dragonRepository: any DragonStateRepositoryProtocol) {
        dragonRepository.statePublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.outfit = state.outfit
            }
            .store(in: &cancellables)
    }

    private func subscribeToStats() {
        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.apply(stats)
            }
            .store(in: &cancellables)
    }

    private func apply(_ stats: WorkoutStats) {
        latestStats = stats
        let updated = Self.exercises(in: session, stats: stats)
        if updated != exercises {
            exercises = updated
        }
    }

    /// The exercise cards. PRs are decided per set by position (`ExerciseSessionRecord.isPR`),
    /// not by set id, so a badge can't land on another set that shares the PR set's id.
    private static func exercises(in session: WorkoutSession, stats: WorkoutStats?) -> [SessionExerciseItem] {
        session.performedExercises.enumerated().map { index, performedExercise in
            SessionExerciseItem(
                index: index,
                performedExercise: performedExercise,
                record: stats?.record(of: performedExercise.exercise.definition, inSessionWithID: session.id)
            )
        }
    }

    /// `nil` when HealthKit has nothing for this session, e.g. the watch couldn't save it.
    /// The `HKWorkout` extensions turn missing statistics into 0, so treat 0 like nil.
    private static func healthValue(_ value: Int?) -> Int? {
        guard let value, value > 0 else { return nil }
        return value
    }
}

// MARK: - Previews
extension SessionDetailViewModel {

    /// A view model over `container`'s stats and heart rate, for previews.
    static func preview(
        session: WorkoutSession,
        container: any DependencyContainerProtocol = MockedDependencyContainer()
    ) -> SessionDetailViewModel {
        SessionDetailViewModel(
            session: session,
            statsService: container.workoutStatsService,
            heartRateProvider: container.heartRateProvider,
            dragonRepository: container.dragonStateRepository,
            workoutRepository: container.workoutTemplateRepository
        )
    }
}
