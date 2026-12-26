//
//  WorkoutSessionInbox.swift
//  WorkoutApp
//
//  Created by Raul Pele on 12.11.2026.
//

import Foundation
import Synchronization

// MARK: - WorkoutSessionInbox
/// Durable hand-off for finished workout sessions, from the watch and from this iPhone.
///
/// There's one for the whole app (`DependencyContainer`), so two can't save the same session at once.
///
/// WatchConnectivity treats a `transferUserInfo` payload as delivered as soon as the
/// delegate method returns, and the watch keeps no copy. Each session is written to disk
/// before that method returns and is only removed once the repository has saved it, so a
/// failed save is retried on the next `drain()` instead of losing the workout.
///
/// It also notes each one down for Workout complete to show.
actor WorkoutSessionInbox {

    // MARK: - Properties
    private let repository: any WorkoutSessionRepository
    private let dragonRepository: any DragonStateRepositoryProtocol
    private let directory: URL
    private let decoder = JSONDecoder()
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: WorkoutSessionInbox.self)
    )

    /// Sessions on disk that `drain()` leaves alone for now. Only in memory: after a relaunch nobody is
    /// coming back for them, so the first drain saves them.
    private let heldIDs = Mutex<Set<UUID>>([])
    /// Noted for Workout complete since launch. A session saved a second time isn't news again.
    private var notedIDs: Set<UUID> = []
    private var isDraining = false
    private var needsAnotherPass = false

    // MARK: - Initializers
    init(
        repository: any WorkoutSessionRepository,
        dragonRepository: any DragonStateRepositoryProtocol,
        directory: URL = .applicationSupportDirectory.appending(path: "PendingWorkoutSessions", directoryHint: .isDirectory)
    ) {
        self.repository = repository
        self.dragonRepository = dragonRepository
        self.directory = directory
    }

    // MARK: - Public Methods
    /// Writes `session` to disk. Synchronous so it finishes before the
    /// WatchConnectivity delegate method returns.
    nonisolated func store(_ session: WorkoutSession) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(session)
        try data.write(to: fileURL(for: session.id), options: .atomic)
    }

    /// Writes `session` to disk, but keeps it out of Sessions until `release(_:)`: more is coming, under the
    /// same ID.
    nonisolated func hold(_ session: WorkoutSession) throws {
        _ = heldIDs.withLock { $0.insert(session.id) }
        do {
            try store(session)
        } catch {
            release(session.id)
            throw error
        }
    }

    /// Lets the next `drain()` save the session.
    nonisolated func release(_ id: UUID) {
        _ = heldIDs.withLock { $0.remove(id) }
    }

    /// Saves every pending session through the repository and removes each one once it's
    /// stored. Sessions that fail to save stay on disk for the next call.
    ///
    /// Calls that arrive while a drain is running are folded into one extra pass, so the
    /// same session is never saved concurrently (the repository's upsert isn't atomic).
    func drain() async {
        guard !isDraining else {
            needsAnotherPass = true
            return
        }
        isDraining = true
        defer { isDraining = false }

        repeat {
            needsAnotherPass = false
            let pendingSessions = pendingSessions()
            await markUnseen(pendingSessions.map(\.session.id))
            for pending in pendingSessions {
                do {
                    try await repository.save(entity: pending.session)
                    // Stored again meanwhile: the newer version is saved by the drain that follows it.
                    guard try Data(contentsOf: pending.url) == pending.data else { continue }
                    try FileManager.default.removeItem(at: pending.url)
                    logger.info("Saved pending workout session \(pending.session.id)")
                } catch {
                    logger.error("Failed to save pending workout session \(pending.session.id), will retry: \(error.localizedDescription)")
                }
            }
        } while needsAnotherPass
    }

    /// Saves a session that couldn't be written to disk.
    func saveDirectly(_ session: WorkoutSession) async throws {
        await markUnseen([session.id])
        try await repository.save(entity: session)
    }

    // MARK: - Private Methods
    /// All of them before the first is saved, so the ones that arrive together are shown together.
    /// The workouts matter more: they're saved whether or not this works.
    private func markUnseen(_ ids: [UUID]) async {
        let ids = ids.filter { !notedIDs.contains($0) }
        guard !ids.isEmpty else { return }
        do {
            try await dragonRepository.update { $0.unseenSessionIDs.formUnion(ids) }
            notedIDs.formUnion(ids)
        } catch {
            logger.error("Failed to note \(ids.count) sessions for Workout complete: \(error.localizedDescription)")
        }
    }

    private nonisolated func fileURL(for id: UUID) -> URL {
        directory.appending(path: "\(id.uuidString).json")
    }

    private func pendingSessions() -> [(url: URL, data: Data, session: WorkoutSession)] {
        let urls: [URL]
        do {
            urls = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        } catch {
            // The directory only exists once something has been stored.
            return []
        }

        let heldFileNames = heldIDs.withLock { ids in Set(ids.map { fileURL(for: $0).lastPathComponent }) }
        return urls
            .filter { $0.pathExtension == "json" && !heldFileNames.contains($0.lastPathComponent) }
            .compactMap { url -> (url: URL, data: Data, session: WorkoutSession)? in
                do {
                    let data = try Data(contentsOf: url)
                    return (url, data, try decoder.decode(WorkoutSession.self, from: data))
                } catch {
                    logger.error("Skipping unreadable pending workout session \(url.lastPathComponent): \(error.localizedDescription)")
                    return nil
                }
            }
    }
}
