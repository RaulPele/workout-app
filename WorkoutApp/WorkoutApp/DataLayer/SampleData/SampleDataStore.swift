//
//  SampleDataStore.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import Foundation

// MARK: - SampleDataStore
/// Remembers what the developer screen created (`SampleDataRecord`), in a small JSON file in
/// Application Support, so "Remove sample data" deletes only that and the debug heart-rate
/// provider can tell sample sessions apart. DEBUG builds only.
actor SampleDataStore {

    // MARK: - Properties
    /// The one the developer screen and the debug heart-rate provider share.
    static let shared = SampleDataStore()

    private let fileURL: URL
    private var cachedRecord: SampleDataRecord?
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: SampleDataStore.self)
    )

    // MARK: - Initializers
    init(fileURL: URL = .applicationSupportDirectory.appending(path: "DeveloperSampleData/sample-data.json")) {
        self.fileURL = fileURL
    }

    // MARK: - Public Methods
    func record() -> SampleDataRecord {
        if let cachedRecord {
            return cachedRecord
        }
        let record = readRecord()
        cachedRecord = record
        return record
    }

    func containsSession(withID id: UUID) -> Bool {
        record().sessionIDs.contains(id)
    }

    /// Adds IDs and saves the file. Returns the updated record.
    @discardableResult
    func insert(
        sessionIDs: some Sequence<UUID> = [],
        templateIDs: some Sequence<UUID> = [],
        exerciseDefinitionIDs: some Sequence<String> = []
    ) throws -> SampleDataRecord {
        var record = record()
        record.sessionIDs.formUnion(sessionIDs)
        record.templateIDs.formUnion(templateIDs)
        record.exerciseDefinitionIDs.formUnion(exerciseDefinitionIDs)
        try write(record)
        return record
    }

    /// Forgets IDs and saves the file. Returns the updated record.
    @discardableResult
    func remove(
        sessionIDs: some Sequence<UUID> = [],
        templateIDs: some Sequence<UUID> = [],
        exerciseDefinitionIDs: some Sequence<String> = []
    ) throws -> SampleDataRecord {
        var record = record()
        record.sessionIDs.subtract(sessionIDs)
        record.templateIDs.subtract(templateIDs)
        record.exerciseDefinitionIDs.subtract(exerciseDefinitionIDs)
        try write(record)
        return record
    }

    // MARK: - Private Methods
    private func readRecord() -> SampleDataRecord {
        guard FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) else { return SampleDataRecord() }
        do {
            return try JSONDecoder().decode(SampleDataRecord.self, from: Data(contentsOf: fileURL))
        } catch {
            logger.error("Couldn't read the sample data record: \(error.localizedDescription)")
            return SampleDataRecord()
        }
    }

    private func write(_ record: SampleDataRecord) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(record).write(to: fileURL, options: .atomic)
        cachedRecord = record
    }
}
#endif
