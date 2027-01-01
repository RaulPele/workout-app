//
//  HomeViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - HomeViewModel
/// The Home tab: the date and a greeting, the streak, and this week's workouts, time and volume
/// against the same days last week, live from the stats engine, and the workout to do next. With no
/// sessions yet it offers to start one, or to build a first workout when there are none. The streak card
/// pushes the dragon's screen in the tab's own stack.
@MainActor
@Observable
final class HomeViewModel {

    // MARK: - Properties
    private(set) var content: HomeContent = .loading
    /// The moment the header and the cards are for. Moves on at each greeting boundary and
    /// at midnight while Home is on screen, and whenever the app comes back.
    private(set) var now: Date
    /// The full-screen workout editor, from "Create a Workout".
    var isCreatingWorkout = false

    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
    @ObservationIgnored private let workoutRepository: any WorkoutRepository
    @ObservationIgnored private let dragonRepository: any DragonStateRepositoryProtocol
    @ObservationIgnored weak var navigationManager: HomeNavigationManager?
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored private var dragonState = DragonState()
    @ObservationIgnored private let phoneWorkout: PhoneWorkoutPresenter
    /// `nil` until they have loaded.
    @ObservationIgnored private var workouts: [Workout]?
    @ObservationIgnored private var workoutsFailedToLoad = false
    @ObservationIgnored private var loadErrorMessage: String?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    /// "Good evening".
    var greeting: String {
        TimeOfDay(date: now, calendar: calendar).greeting
    }

    /// "Thursday, 10 December", in the user's own date format.
    var dateLine: String {
        now.formatted(Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).weekday(.wide).day().month(.wide))
    }

    /// Not while a workout is running: that one is in the bar above the tabs.
    var canStart: Bool {
        !phoneWorkout.hasWorkout
    }

    // MARK: - Initializers
    init(
        statsService: any WorkoutStatsServiceProtocol,
        workoutRepository: any WorkoutRepository,
        dragonRepository: any DragonStateRepositoryProtocol,
        phoneWorkout: PhoneWorkoutPresenter,
        navigationManager: HomeNavigationManager?,
        calendar: Calendar = .current
    ) {
        self.statsService = statsService
        self.workoutRepository = workoutRepository
        self.dragonRepository = dragonRepository
        self.phoneWorkout = phoneWorkout
        self.navigationManager = navigationManager
        self.calendar = calendar
        self.now = .now
        subscribeToDragon()
        subscribeToStats()
        subscribeToWorkouts()
    }

    // MARK: - Public Methods
    /// Loads the sessions and workouts the first time (local reads; nothing new syncs). Later
    /// calls only bring the day and the week up to date.
    func load() async {
        refreshNow()
        if stats == nil {
            // First, so he never shows up in the wrong clothes. Without it he wears his own.
            try? await dragonRepository.loadData()
            await reloadStats()
        }
        if workouts == nil {
            await reloadWorkouts()
        }
    }

    /// Reads the sessions and workouts again, which publishes fresh stats.
    func reload() async {
        await reloadStats()
        await reloadWorkouts()
    }

    /// Wakes at the next greeting boundary or midnight and brings Home up to date, until the
    /// calling task is cancelled (when Home goes off screen).
    func keepCurrent() async {
        while !Task.isCancelled {
            let next = TimeOfDay.nextChange(after: .now, calendar: calendar)
            do {
                try await Task.sleep(for: .seconds(max(1, next.timeIntervalSinceNow)))
            } catch {
                return
            }
            refreshNow()
        }
    }

    /// Brings the greeting, the date, the streak and "this week" up to the current moment, e.g.
    /// when the app comes back in the morning.
    func refreshNow() {
        if let stats {
            apply(stats.updating(now: .now))
        } else {
            updateClock(to: .now)
        }
    }

    func handleCreateWorkoutTapped() {
        isCreatingWorkout = true
    }

    /// Starts the workout that's up next.
    func handleStartTapped() {
        guard let upNext = content.upNext else { return }
        phoneWorkout.start(upNext)
    }

    func handleStartFreestyleTapped() {
        phoneWorkout.startFreestyle()
    }

    func handleDragonTapped() {
        navigationManager?.push(DragonRoute())
    }

    // MARK: - Private Methods
    private func reloadStats() async {
        do {
            try await statsService.loadData()
            loadErrorMessage = nil
        } catch {
            loadErrorMessage = "Your sessions couldn't be loaded."
        }
        updateContent()
    }

    private func reloadWorkouts() async {
        do {
            try await workoutRepository.loadData()
            workoutsFailedToLoad = false
        } catch {
            workoutsFailedToLoad = true
        }
        updateContent()
    }

    private func subscribeToDragon() {
        dragonRepository.statePublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.dragonState = state
                self?.updateContent()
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

    /// Skips the repository's first value: before anything has loaded it's an empty placeholder,
    /// which would read as "no workouts".
    private func subscribeToWorkouts() {
        workoutRepository.entitiesPublisher
            .dropFirst()
            .receive(on: RunLoop.main)
            .sink { [weak self] workouts in
                guard let self else { return }
                self.workouts = workouts
                workoutsFailedToLoad = false
                updateContent()
            }
            .store(in: &cancellables)
    }

    private func apply(_ stats: WorkoutStats) {
        self.stats = stats
        updateClock(to: stats.now)
        updateContent()
    }

    /// Only when the greeting or the day changes, so the header doesn't redraw for nothing.
    private func updateClock(to date: Date) {
        let isSameMoment = calendar.isDate(date, inSameDayAs: now)
            && TimeOfDay(date: date, calendar: calendar) == TimeOfDay(date: now, calendar: calendar)
        if !isSameMoment {
            now = date
        }
    }

    private func updateContent() {
        let updated = HomeContent(
            stats: stats,
            dragonState: dragonState,
            workouts: workouts,
            workoutsFailedToLoad: workoutsFailedToLoad,
            loadErrorMessage: loadErrorMessage
        )
        if updated != content {
            content = updated
        }
    }
}
