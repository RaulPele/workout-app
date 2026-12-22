//
//  YourDragonViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - YourDragonViewModel
/// The "Your dragon" screen, live from the stats engine and his saved outfit. Changing what he
/// wears saves it, and he flexes in whatever he put on.
@MainActor
@Observable
final class YourDragonViewModel {

    // MARK: - Properties
    /// `nil` until the first stats arrive.
    private(set) var content: YourDragonContent?
    /// The last thing he was asked to do.
    private(set) var reaction: DragonReaction?
    var isShowingSaveError = false

    @ObservationIgnored private let dragonRepository: any DragonStateRepositoryProtocol
    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored private var state = DragonState()
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Initializers
    init(statsService: any WorkoutStatsServiceProtocol, dragonRepository: any DragonStateRepositoryProtocol) {
        self.dragonRepository = dragonRepository

        dragonRepository.statePublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.state = state
                self?.updateContent()
            }
            .store(in: &cancellables)

        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.stats = stats
                self?.updateContent()
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods
    /// Brings the streak and the heat up to the current moment, e.g. when the app comes back in
    /// the morning with the screen still open.
    func refreshNow() {
        guard let stats else { return }
        self.stats = stats.updating(now: .now)
        updateContent()
    }

    /// Puts it on, or takes it off when he's wearing it.
    func handleWardrobeTapped(_ item: WardrobeItem) async {
        guard let content, !item.isLocked else { return }

        var updated = state
        updated.outfit = content.dragon.outfit.toggling(item.clothing)
        do {
            try await dragonRepository.save(entity: updated)
            if updated.outfit.wears(item.clothing) {
                reaction = DragonReaction(move: .flex)
            }
        } catch {
            isShowingSaveError = true
        }
    }

    // MARK: - Private Methods
    private func updateContent() {
        guard let stats else { return }
        let updated = YourDragonContent(stats: stats, state: state)
        if updated != content {
            content = updated
        }
    }
}
