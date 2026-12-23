//
//  SwiftDataManager.swift
//  WorkoutApp
//
//  Created by Raul Pele on 21.01.2026.
//

import Foundation
import SwiftData
import Playgrounds
import FoundationModels

// MARK: - Conversion Protocols

protocol DomainConvertible {
    associatedtype DomainType
    func toDomain() -> DomainType
}

protocol SwiftDataConvertible {
    associatedtype DTO: DomainConvertible & PersistentModel
    var dto: DTO { get }
    func update(_ existingDTO: DTO)
}

// MARK: - SwiftDataManager

actor SwiftDataManager {
    
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
        category: "SwiftDataManager"
    )
    
    static let shared: SwiftDataManager = {
        let schema = Schema([
            WorkoutDTO.self,
            WorkoutSessionDTO.self,
            ExerciseDefinitionDTO.self,
            UserExerciseDefinitionDTO.self,
            DragonStateDTO.self,
        ])
        
        
        do {
            let container = try ModelContainer(for: schema)
            return SwiftDataManager(modelContainer: container)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
    
    private let modelContainer: ModelContainer
    
    private init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        logger.info("SwiftDataManager initialized")
    }
    
    // MARK: - Model Access
    /// Runs `work` with a context of its own, one call at a time.
    ///
    /// Stored models aren't thread-safe: reading them while something else loads crashes. Read and change
    /// them only inside `work`, save there, and return plain values.
    func withContext<Result>(_ work: (ModelContext) throws -> Result) throws -> Result {
        try work(ModelContext(modelContainer))
    }
}

class SwiftDataDataSource<T: SwiftDataConvertible> where T: Identifiable, T.DTO.DomainType == T {

    private let manager = SwiftDataManager.shared
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
        category: "SwiftDataDataSource"
    )

    func save(entity: T) async throws {
        do {
            try await manager.withContext { context in
                if let existing = try storedDTOs(in: context).first(where: { $0.toDomain().id == entity.id }) {
                    entity.update(existing)
                } else {
                    context.insert(entity.dto)
                }
                try context.save()
            }
        } catch {
            let entityType = String(describing: T.self)
            logger.error("Failed to save domain entity of type: \(entityType), error: \(error.localizedDescription)")
            throw error
        }
    }

    /// Upserts every entity with one fetch and one save, for batches the per-entity `save` would
    /// make slow (each call fetches everything).
    func save(entities: [T]) async throws {
        guard !entities.isEmpty else { return }

        do {
            try await manager.withContext { context in
                var existingByID: [T.ID: T.DTO] = [:]
                for dto in try storedDTOs(in: context) {
                    existingByID[dto.toDomain().id] = dto
                }

                for entity in entities {
                    if let existing = existingByID[entity.id] {
                        entity.update(existing)
                    } else {
                        context.insert(entity.dto)
                    }
                }
                try context.save()
            }
        } catch {
            let entityType = String(describing: T.self)
            logger.error("Failed to save \(entities.count) domain entities of type: \(entityType), error: \(error.localizedDescription)")
            throw error
        }
    }

    func fetchAll() async throws -> [T] {
        try await manager.withContext { context in
            try storedDTOs(in: context).map { $0.toDomain() }
        }
    }

    /// Deletes the entities with these IDs in one save; IDs with nothing stored are skipped.
    /// Returns how many were deleted.
    @discardableResult
    func delete(ids: Set<T.ID>) async throws -> Int {
        guard !ids.isEmpty else { return 0 }

        do {
            let deletedCount = try await manager.withContext { context in
                let toDelete = try storedDTOs(in: context).filter { ids.contains($0.toDomain().id) }
                toDelete.forEach(context.delete)
                try context.save()
                return toDelete.count
            }
            guard deletedCount > 0 else { return 0 }

            logger.info("Deleted \(deletedCount) entities of type: \(String(describing: T.self))")
            return deletedCount
        } catch {
            let entityType = String(describing: T.self)
            logger.error("Failed to delete \(ids.count) entities of type: \(entityType), error: \(error.localizedDescription)")
            throw error
        }
    }

    func delete(entity: T) async throws {
        let entityId = entity.id

        do {
            let isDeleted = try await manager.withContext { context in
                guard let dto = try storedDTOs(in: context).first(where: { $0.toDomain().id == entityId }) else { return false }
                context.delete(dto)
                try context.save()
                return true
            }

            guard isDeleted else {
                let entityType = String(describing: T.self)
                logger.debug("No DTO found to delete for entity of type: \(entityType), id: \(entityId)")
                return
            }

            logger.info("Successfully deleted entity of type: \(String(describing: T.self)), id: \(entityId)")
        } catch {
            let entityType = String(describing: T.self)
            logger.error("Failed to delete domain entity of type: \(entityType), id: \(entityId), error: \(error.localizedDescription)")
            throw error
        }
    }

    // MARK: - Private Methods
    private func storedDTOs(in context: ModelContext) throws -> [T.DTO] {
        try context.fetch(FetchDescriptor<T.DTO>())
    }
}
