//
//  AchievementsViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - AchievementsViewModel
/// The achievements for the Account card and the list it opens. They share one, so both follow
/// every change to the sessions.
@MainActor
@Observable
final class AchievementsViewModel {

    // MARK: - Properties
    /// `nil` until the sessions have loaded, so nothing reads "0 of 12" before that's known.
    private(set) var summary: AchievementsSummary?

    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Initializers
    init(statsService: any WorkoutStatsServiceProtocol) {
        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.apply(stats)
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods
    /// Brings "this week" and the dates up to the current moment, e.g. when the app comes back
    /// with the screen still open.
    func refreshNow() {
        guard let stats else { return }
        apply(stats.updating(now: .now))
    }

    // MARK: - Private Methods
    private func apply(_ stats: WorkoutStats) {
        self.stats = stats
        let updated = AchievementsSummary(stats: stats)
        if updated != summary {
            summary = updated
        }
    }
}
