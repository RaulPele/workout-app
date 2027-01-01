//
//  WorkoutCompletePresenter.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - WorkoutCompletePresenter
/// Decides when Workout complete has something to show: sessions finished on the Watch or on this iPhone
/// that haven't been shown yet. Those are saved with the dragon's state, so a workout that arrived
/// while the app was closed is shown the next time it's open.
@MainActor
@Observable
final class WorkoutCompletePresenter {

    // MARK: - Properties
    /// The screen that's up.
    var presented: WorkoutCompleteViewModel?
    /// There are sessions to show, once nothing else is open.
    private(set) var hasNews = false

    @ObservationIgnored private let dragonRepository: any DragonStateRepositoryProtocol
    @ObservationIgnored private let workoutRepository: any WorkoutRepository
    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored private var state = DragonState()
    /// Shown since launch, so a failed save can't bring the screen back up.
    @ObservationIgnored private var shownSessionIDs: Set<UUID> = []
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    private var unseenSessionIDs: Set<UUID> {
        state.unseenSessionIDs.subtracting(shownSessionIDs)
    }

    // MARK: - Initializers
    init(
        statsService: any WorkoutStatsServiceProtocol,
        dragonRepository: any DragonStateRepositoryProtocol,
        workoutRepository: any WorkoutRepository
    ) {
        self.dragonRepository = dragonRepository
        self.workoutRepository = workoutRepository

        // Sessions that arrive together are saved one after the other: wait for the last of them.
        statsService.statsPublisher
            .combineLatest(dragonRepository.statePublisher)
            .debounce(for: .seconds(0.4), scheduler: RunLoop.main)
            .sink { [weak self] stats, state in
                self?.stats = stats
                self?.state = state
                self?.updateHasNews()
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods
    /// Puts the screen up with everything that hasn't been shown. From then on it has been.
    func present(onOpenSession: @escaping (WorkoutSession) -> Void) {
        let sessionIDs = unseenSessionIDs
        guard presented == nil, let stats,
              let news = WorkoutNews(sessionIDs: sessionIDs, stats: stats.updating(now: .now)) else { return }

        presented = WorkoutCompleteViewModel(
            content: WorkoutCompleteContent(news: news, stats: stats, state: state),
            workoutRepository: workoutRepository,
            onDone: { [weak self] in
                self?.presented = nil
            },
            onOpenSession: { [weak self] in
                onOpenSession(news.session)
                self?.presented = nil
            }
        )
        markShown(sessionIDs)
    }

    // MARK: - Private Methods
    private func updateHasNews() {
        guard let stats else { return }
        // Not the ones that are still on their way into the store.
        let arrived = stats.sessions.filter { unseenSessionIDs.contains($0.id) }
        hasNews = arrived.contains(where: \.hasLoggedSets)
        if !hasNews, !arrived.isEmpty {
            markShown(Set(arrived.map(\.id)))
        }
    }

    private func markShown(_ sessionIDs: Set<UUID>) {
        shownSessionIDs.formUnion(sessionIDs)
        hasNews = false
        Task {
            try? await dragonRepository.update { $0.unseenSessionIDs.subtract(sessionIDs) }
        }
    }
}
