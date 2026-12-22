//
//  DragonStateRepository.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Combine
import Foundation

// MARK: - Protocol
/// The dragon's one saved record. `entitiesPublisher` is empty until something was saved.
protocol DragonStateRepositoryProtocol: Repository where T == DragonState {
    /// Changes part of the saved state. Changes wait for one another, so a new outfit and a
    /// workout that arrives at the same moment can't overwrite each other.
    @MainActor
    func update(_ change: @escaping (inout DragonState) -> Void) async throws
}

extension DragonStateRepositoryProtocol {
    /// The saved state, or a new dragon's.
    var statePublisher: AnyPublisher<DragonState, Never> {
        entitiesPublisher
            .map { $0.first ?? DragonState() }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }
}

// MARK: - Live Implementation
class DragonStateRepository: DragonStateRepositoryProtocol {

    // MARK: - Properties
    private let localDataSource = SwiftDataDataSource<DragonState>()
    private let statesSubject = CurrentValueSubject<[DragonState], Never>([])
    @MainActor private var latestUpdate: Task<Void, Error>?

    var entitiesPublisher: AnyPublisher<[DragonState], Never> {
        statesSubject.eraseToAnyPublisher()
    }

    // MARK: - Repository
    func loadData() async throws {
        let states = try await localDataSource.fetchAll()
        statesSubject.send(states)
    }

    func save(entity: DragonState) async throws {
        try await localDataSource.save(entity: entity)
        try await loadData()
    }

    // MARK: - DragonStateRepositoryProtocol
    @MainActor
    func update(_ change: @escaping (inout DragonState) -> Void) async throws {
        let previousUpdate = latestUpdate
        let update = Task {
            _ = await previousUpdate?.result
            var state = try await localDataSource.fetchAll().first ?? DragonState()
            change(&state)
            try await save(entity: state)
        }
        latestUpdate = update
        try await update.value
    }
}

// MARK: - SwiftDataConvertible
extension DragonState: SwiftDataConvertible {

    var dto: DragonStateDTO {
        DragonStateDTO(from: self)
    }

    func update(_ existingDTO: DragonStateDTO) {
        existingDTO.apply(self)
    }
}

// MARK: - Mocked Implementation
class MockedDragonStateRepository: DragonStateRepositoryProtocol {

    private let statesSubject: CurrentValueSubject<[DragonState], Never>

    var entitiesPublisher: AnyPublisher<[DragonState], Never> {
        statesSubject.eraseToAnyPublisher()
    }

    init(state: DragonState = DragonState()) {
        statesSubject = CurrentValueSubject([state])
    }

    func loadData() async throws {}

    func save(entity: DragonState) async throws {
        statesSubject.send([entity])
    }

    @MainActor
    func update(_ change: @escaping (inout DragonState) -> Void) async throws {
        var state = statesSubject.value.first ?? DragonState()
        change(&state)
        statesSubject.send([state])
    }
}
