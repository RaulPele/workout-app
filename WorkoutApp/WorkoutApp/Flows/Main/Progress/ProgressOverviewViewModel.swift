//
//  ProgressOverviewViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - ProgressOverviewViewModel
/// The Progress tab's root, live from the stats engine: for the selected range, the
/// fastest-improving lift, volume per week or month and sets per muscle group. "All sessions"
/// pushes the Sessions list and the insight pushes Exercise detail, in the tab's own stack.
@MainActor
@Observable
final class ProgressOverviewViewModel {

    // MARK: - Properties
    /// 8 weeks to start with, as on the board: long enough for a lift to have 3 sessions.
    var selectedRange: StatsRange = .eightWeeks {
        didSet {
            guard selectedRange != oldValue else { return }
            updateContent()
        }
    }
    /// `nil` until the first stats arrive.
    private(set) var content: ProgressContent?
    private(set) var loadErrorMessage: String?

    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
    @ObservationIgnored weak var navigationManager: WorkoutSessionsNavigationManager?
    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var showsLoadError: Bool {
        content == nil && loadErrorMessage != nil
    }

    // MARK: - Initializers
    init(statsService: any WorkoutStatsServiceProtocol, navigationManager: WorkoutSessionsNavigationManager?) {
        self.statsService = statsService
        self.navigationManager = navigationManager
        subscribeToStats()
    }

    // MARK: - Public Methods
    /// Loads the sessions the first time (a local read; nothing syncs). Later calls only bring
    /// "this week" up to date, in case the app stayed open past midnight.
    func load() async {
        if let stats {
            apply(stats.updating(now: .now))
            return
        }
        await reload()
    }

    /// Reads the sessions again, which publishes fresh stats.
    func reload() async {
        do {
            try await statsService.loadData()
            loadErrorMessage = nil
        } catch {
            loadErrorMessage = "Your sessions couldn't be loaded."
        }
    }

    func handleAllSessionsTapped() {
        navigationManager?.push(SessionListRoute())
    }

    func handleInsightTapped() {
        guard let insight = content?.insight else { return }
        navigationManager?.push(ExerciseDetailRoute(definition: insight.definition))
    }

    // MARK: - Private Methods
    private func subscribeToStats() {
        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.apply(stats)
            }
            .store(in: &cancellables)
    }

    private func apply(_ stats: WorkoutStats) {
        self.stats = stats
        updateContent()
    }

    private func updateContent() {
        guard let stats else { return }
        let updated = ProgressContent(stats: stats, range: selectedRange)
        if updated != content {
            content = updated
        }
    }
}
