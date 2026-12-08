//
//  WorkoutStatsServiceProtocol.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Combine
import Foundation

// MARK: - WorkoutStatsServiceProtocol
/// Serves `WorkoutStats` over the sessions in `workoutRepository`, recomputed whenever they
/// change. Get it from `dependencyContainer.workoutStatsService`.
protocol WorkoutStatsServiceProtocol: AnyObject {

    /// The latest stats, with `now` set to the moment each value is delivered. Emits once the
    /// sessions have loaded (never for the repository's empty placeholder), then on every change.
    /// Values can arrive on any thread: use `.receive(on: RunLoop.main)` in view models.
    var statsPublisher: AnyPublisher<WorkoutStats, Never> { get }

    /// Loads the sessions, which publishes fresh stats. A local read; it doesn't talk to the watch.
    func loadData() async throws
}
