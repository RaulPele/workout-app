//
//  WorkoutStatsService.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Combine
import Foundation

// MARK: - WorkoutStatsService
/// Recomputes `WorkoutStats` every time the session repository publishes. A year of sessions is
/// about 200, which takes a few milliseconds.
final class WorkoutStatsService: WorkoutStatsServiceProtocol {

    // MARK: - Properties
    private let workoutRepository: any WorkoutSessionRepository
    private let statsSubject = CurrentValueSubject<WorkoutStats?, Never>(nil)
    private var cancellable: AnyCancellable?

    var statsPublisher: AnyPublisher<WorkoutStats, Never> {
        statsSubject
            .compactMap { $0?.updating(now: .now) }
            .eraseToAnyPublisher()
    }

    // MARK: - Initializers
    /// Create it right after the repository, before anything loads: the subscription skips the
    /// repository's first value, its empty placeholder.
    init(workoutRepository: any WorkoutSessionRepository, calendar: Calendar = .current) {
        self.workoutRepository = workoutRepository
        cancellable = workoutRepository.entitiesPublisher
            .dropFirst()
            .map { sessions in WorkoutStats(sessions: sessions, now: .now, calendar: calendar) }
            .sink { [weak self] stats in
                self?.statsSubject.send(stats)
            }
    }

    // MARK: - Public Methods
    func loadData() async throws {
        try await workoutRepository.loadData()
    }
}
