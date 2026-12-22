//
//  DragonFile.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import RiveRuntime

// MARK: - DragonFile
/// The dragon's Rive file, read once and shared by every `DragonView`. It holds all his stages.
///
/// `ember_dragon.riv` comes from the RivePlayground project, where its data contract is described
/// (`docs/EmberDragon.md`). To update him, publish it there and replace the file here.
@MainActor
enum DragonFile {

    // MARK: - Properties
    private static var loading: Task<File, any Error>?

    // MARK: - Public Methods
    static func shared() async throws -> File {
        if let loading {
            return try await loading.value
        }
        let task = Task {
            // The worker is a thread with a GPU context, so the app has just this one.
            let worker = try await Worker()
            return try await File(source: .local("ember_dragon", .main), worker: worker)
        }
        loading = task
        do {
            return try await task.value
        } catch {
            // The next dragon tries again.
            loading = nil
            throw error
        }
    }
}
