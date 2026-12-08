//
//  MockedWorkoutStatsService.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Combine
import Foundation

// MARK: - MockedWorkoutStatsService
/// Stats over fixed sessions, the sample history by default, available straight away.
final class MockedWorkoutStatsService: WorkoutStatsServiceProtocol {

    // MARK: - Properties
    private let statsSubject: CurrentValueSubject<WorkoutStats, Never>

    var statsPublisher: AnyPublisher<WorkoutStats, Never> {
        statsSubject.eraseToAnyPublisher()
    }

    // MARK: - Initializers
    /// Pass `[]` for the empty state.
    init(sessions: [WorkoutSession] = SampleHistory.preview.sessions, now: Date = .now, calendar: Calendar = .current) {
        statsSubject = CurrentValueSubject(WorkoutStats(sessions: sessions, now: now, calendar: calendar))
    }

    // MARK: - Public Methods
    func loadData() async throws {
        statsSubject.send(statsSubject.value)
    }
}
