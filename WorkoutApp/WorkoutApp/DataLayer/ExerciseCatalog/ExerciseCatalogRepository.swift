//
//  ExerciseCatalogRepository.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - Protocol
/// Read-only: the user's own exercises are in `UserExerciseLibraryRepositoryProtocol`.
protocol ExerciseCatalogRepositoryProtocol {
    func catalog() async throws -> ExerciseCatalog
}

// MARK: - Live Implementation
/// Reads the catalog from the app bundle the first time it's asked for, and keeps it. An actor, so that
/// happens off the main thread and only once.
actor ExerciseCatalogRepository: ExerciseCatalogRepositoryProtocol {

    // MARK: - Properties
    private var loadedCatalog: ExerciseCatalog?
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: ExerciseCatalogRepository.self)
    )

    // MARK: - ExerciseCatalogRepositoryProtocol
    func catalog() async throws -> ExerciseCatalog {
        if let loadedCatalog { return loadedCatalog }

        let exercises = try decode([ExerciseDefinition].self, from: "ExerciseCatalog")
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        // Grouped by main muscle, to make the file easier to go through.
        let wellKnownIDs = try Set(decode([String: [String]].self, from: "WellKnownExercises").values.joined())
        let marks = try decode([String: [String: ExerciseMarks]].self, from: "ExerciseMarks").values
            .reduce(into: [:]) { $0.merge($1) { first, _ in first } }
        let catalog = ExerciseCatalog(
            exercises: exercises,
            wellKnownExercises: exercises.filter { wellKnownIDs.contains($0.id) },
            marks: marks
        )
        logger.info("Loaded \(catalog.exercises.count) exercises, \(catalog.wellKnownExercises.count) well-known")
        loadedCatalog = catalog
        return catalog
    }

    // MARK: - Private Methods
    private func decode<Value: Decodable>(_ type: Value.Type, from resource: String) throws -> Value {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode(type, from: Data(contentsOf: url))
    }
}

// MARK: - Mocked Implementation
class MockedExerciseCatalogRepository: ExerciseCatalogRepositoryProtocol {

    func catalog() async throws -> ExerciseCatalog {
        ExerciseCatalog(
            exercises: [.mockedBBBenchPress, .mockedBBSquats, .mockedPullUp],
            wellKnownExercises: [.mockedBBBenchPress, .mockedBBSquats],
            marks: [
                ExerciseDefinition.mockedBBBenchPress.id: .mockedBBBenchPress,
                ExerciseDefinition.mockedBBSquats.id: .mockedBBSquats
            ]
        )
    }
}
