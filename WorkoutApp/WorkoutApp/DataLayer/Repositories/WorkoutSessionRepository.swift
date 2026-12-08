//
//  WorkoutRepository.swift
//  WorkoutApp
//
//  Created by Raul Pele on 03.05.2023.
//

import Combine
import Foundation

protocol WorkoutSessionRepository: Repository where T == WorkoutSession {

    /// Saves many sessions at once and publishes once, e.g. a year of sample history.
    func save(entities: [WorkoutSession]) async throws

    /// Deletes the sessions with these IDs and republishes. IDs with nothing stored are skipped.
    func delete(ids: Set<UUID>) async throws
}

// MARK: - SwiftDataConvertible
extension WorkoutSession: SwiftDataConvertible {

    var dto: WorkoutSessionDTO {
        WorkoutSessionDTO(from: self)
    }

    func update(_ existingDTO: WorkoutSessionDTO) {
        existingDTO.title = title
        existingDTO.workoutTemplate = workoutTemplate
        existingDTO.performedExercises = performedExercises
        existingDTO.averageHeartRate = averageHeartRate
        existingDTO.duration = duration
        existingDTO.startDate = startDate
        existingDTO.endDate = endDate
        existingDTO.totalCalories = totalCalories
        existingDTO.activeCalories = activeCalories
    }
}

// MARK: - WorkoutSessionAPIRepository
class WorkoutSessionAPIRepository: WorkoutSessionRepository {

    // MARK: - Properties
    private let localDataSource = SwiftDataDataSource<WorkoutSession>()
    private let sessionsSubject = CurrentValueSubject<[WorkoutSession], Never>([])

    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
        category: "WorkoutSessionRepository"
    )

    var entitiesPublisher: AnyPublisher<[WorkoutSession], Never> {
        sessionsSubject.eraseToAnyPublisher()
    }

    // MARK: - Public Methods
    /// Publishes every stored session. SwiftData is the source of truth: sessions arrive
    /// from the watch before HealthKit has synced the matching workout to the phone, so
    /// gating on HealthKit would hide a just-finished workout.
    func loadData() async throws {
        let sessions: [WorkoutSession] = try await localDataSource.fetchAll()
        sessionsSubject.send(sessions)
    }

    func save(entity: WorkoutSession) async throws {
        logger.debug("Saving workout session: \(entity.title ?? "untitled") (ID: \(entity.id))")
        do {
            try await localDataSource.save(entity: entity)
            logger.info("Successfully saved workout session (ID: \(entity.id))")
            try await loadData()
        } catch {
            logger.error("Failed to save workout session (ID: \(entity.id)), error: \(error.localizedDescription)")
            throw error
        }
    }

    func save(entities: [WorkoutSession]) async throws {
        logger.debug("Saving \(entities.count) workout sessions")
        try await localDataSource.save(entities: entities)
        logger.info("Saved \(entities.count) workout sessions")
        try await loadData()
    }

    func delete(ids: Set<UUID>) async throws {
        let deletedCount = try await localDataSource.delete(ids: ids)
        logger.info("Deleted \(deletedCount) workout sessions")
        try await loadData()
    }
}

// MARK: - MockedWorkoutSessionRepository
/// Sessions in memory: the sample history by default (`WorkoutSession.mockedHistory`).
class MockedWorkoutSessionRepository: WorkoutSessionRepository {

    private var sessions: [WorkoutSession]
    private let sessionsSubject = CurrentValueSubject<[WorkoutSession], Never>([])

    var entitiesPublisher: AnyPublisher<[WorkoutSession], Never> {
        sessionsSubject.eraseToAnyPublisher()
    }

    init(sessions: [WorkoutSession] = WorkoutSession.mockedHistory) {
        self.sessions = sessions
    }

    func loadData() async throws {
        sessionsSubject.send(sessions)
    }

    func save(entity: WorkoutSession) async throws {
        try await save(entities: [entity])
    }

    func save(entities: [WorkoutSession]) async throws {
        for entity in entities {
            if let index = sessions.firstIndex(where: { $0.id == entity.id }) {
                sessions[index] = entity
            } else {
                sessions.append(entity)
            }
        }
        try await loadData()
    }

    func delete(ids: Set<UUID>) async throws {
        sessions.removeAll { ids.contains($0.id) }
        try await loadData()
    }
}

// MARK: - MockedWorkoutSessionEmptyRepository
class MockedWorkoutSessionEmptyRepository: WorkoutSessionRepository {

    private let sessionsSubject = CurrentValueSubject<[WorkoutSession], Never>([])

    var entitiesPublisher: AnyPublisher<[WorkoutSession], Never> {
        sessionsSubject.eraseToAnyPublisher()
    }

    func loadData() async throws {
        sessionsSubject.send([])
    }

    func save(entity: WorkoutSession) async throws {
        try await loadData()
    }

    func save(entities: [WorkoutSession]) async throws {
        try await loadData()
    }

    func delete(ids: Set<UUID>) async throws {
        try await loadData()
    }
}
