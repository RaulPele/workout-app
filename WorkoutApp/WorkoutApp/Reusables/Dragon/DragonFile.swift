//
//  DragonFile.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import RiveRuntime

// MARK: - DragonFile
/// The dragon's Rive files. Each is read once and holds all his stages. The raw values are the
/// files' names.
///
/// `ember_dragon.riv` comes from the RivePlayground project, where its data contract is described
/// (`docs/EmberDragon.md`). `share_dragon.riv` is the same scene with more fire, so when he
/// changes, publish and replace both.
@MainActor
enum DragonFile: String {
    /// The one on screen, shared by every `DragonView`.
    case live = "ember_dragon"
    /// The one in `DragonSnapshot`'s pictures. The same dragon, who also breathes fire while he
    /// flexes and flies.
    case sharing = "share_dragon"

    // MARK: - Properties
    private static var files: [DragonFile: Task<File, any Error>] = [:]
    private static var worker: Task<Worker, any Error>?

    // MARK: - Public Methods
    func load() async throws -> File {
        if let loading = Self.files[self] {
            return try await loading.value
        }
        let task = Task {
            try await File(source: .local(rawValue, .main), worker: Self.sharedWorker())
        }
        Self.files[self] = task
        do {
            return try await task.value
        } catch {
            // The next dragon tries again.
            Self.files[self] = nil
            throw error
        }
    }

    // MARK: - Private Methods
    /// The worker is a thread with a GPU context, so the app has just this one.
    private static func sharedWorker() async throws -> Worker {
        if let worker {
            return try await worker.value
        }
        let task = Task { try await Worker() }
        worker = task
        do {
            return try await task.value
        } catch {
            worker = nil
            throw error
        }
    }
}
