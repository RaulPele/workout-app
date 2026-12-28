//
//  WorkoutCompleteViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import Observation

// MARK: - WorkoutCompleteViewModel
/// Workout complete's content, fixed when it comes up, its two ways out, and sharing the workout.
@MainActor
@Observable
final class WorkoutCompleteViewModel: Identifiable {

    // MARK: - Properties
    let content: WorkoutCompleteContent
    /// The dragon's reaction to the news.
    let reaction: DragonReaction?
    /// The share screen, while it's open.
    var share: ShareWorkoutViewModel?

    @ObservationIgnored private let onDone: () -> Void
    @ObservationIgnored private let onOpenSession: () -> Void

    // MARK: - Initializers
    init(content: WorkoutCompleteContent, onDone: @escaping () -> Void, onOpenSession: @escaping () -> Void) {
        self.content = content
        self.reaction = content.move.map { DragonReaction(move: $0) }
        self.onDone = onDone
        self.onOpenSession = onOpenSession
    }

    // MARK: - Public Methods
    func handleShareTapped() {
        guard let card = content.shareCard else { return }
        share = ShareWorkoutViewModel(content: card) { [weak self] in
            self?.share = nil
        }
    }

    func handleDoneTapped() {
        onDone()
    }

    func handleSessionTapped() {
        onOpenSession()
    }
}

// MARK: - Previews
extension WorkoutCompleteViewModel {

    /// The news about the last `count` of `sessions`.
    static func preview(sessions: [WorkoutSession], count: Int = 1, now: Date = .now) -> WorkoutCompleteViewModel? {
        let stats = WorkoutStats(sessions: sessions, now: now)
        guard let news = WorkoutNews(sessionIDs: Set(stats.sessions.suffix(count).map(\.id)), stats: stats) else { return nil }
        return WorkoutCompleteViewModel(
            content: WorkoutCompleteContent(news: news, stats: stats, state: DragonState()),
            onDone: {},
            onOpenSession: {}
        )
    }
}
