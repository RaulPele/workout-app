//
//  ExerciseKey.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - ExerciseKey
/// How the stats engine tells exercises apart across sessions.
///
/// Catalog and library exercises are keyed on their definition's `id`. Exercises saved before
/// the catalog decode as `ExerciseDefinition.legacy(name:)`, which makes a new random `id` on
/// every decode, so those are keyed on their lowercased name instead.
struct ExerciseKey: Hashable, Sendable, CustomStringConvertible {

    // MARK: - Properties
    let rawValue: String

    var description: String { rawValue }

    // MARK: - Initializers
    init(_ definition: ExerciseDefinition) {
        if definition.mayHaveUnstableID {
            let name = definition.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            rawValue = "name:\(name)"
        } else {
            rawValue = "id:\(definition.id)"
        }
    }
}

// MARK: - ExerciseDefinition
extension ExerciseDefinition {

    /// Whether this looks like `ExerciseDefinition.legacy(name:)`: a UUID `id` and nothing else
    /// filled in. Its `id` can't be trusted across decodes, so it's identified by name.
    ///
    /// A library exercise saved with no muscles and no equipment looks the same, so it's keyed
    /// on its name too; renaming it starts a new history.
    var mayHaveUnstableID: Bool {
        UUID(uuidString: id) != nil
            && primaryMuscles.isEmpty
            && secondaryMuscles.isEmpty
            && equipment == nil
            && force == nil
            && mechanic == nil
            && instructions.isEmpty
            && images.isEmpty
    }
}

// MARK: - Exercise
extension Exercise {
    var key: ExerciseKey { ExerciseKey(definition) }
}
