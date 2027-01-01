//
//  ExerciseListFilter.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - ExerciseListFilter
/// What the exercise list is narrowed down to.
struct ExerciseListFilter: Hashable {

    // MARK: - Properties
    var searchText = ""
    /// `nil` for "All".
    var group: ExerciseListGroup?
    var equipment: ExerciseListEquipment = .any

    // MARK: - Computed Properties
    var query: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isActive: Bool {
        !query.isEmpty || group != nil || equipment != .any
    }

    // MARK: - Methods
    /// The matching ones, in the list's order: by name, or best match first when searching.
    func apply(to items: [ExerciseListItem]) -> [ExerciseListItem] {
        let words = ExerciseListItem.words(in: query)
        let matches = items.filter { item in
            (group?.contains(item) ?? true) && equipment.contains(item) && item.matches(words: words)
        }
        guard !words.isEmpty else { return matches }

        // Known names first, and the ones that start with what was typed before the ones that have it inside.
        let ranked = Dictionary(grouping: matches) { item in
            (item.isInTopSection ? 0 : 2) + (item.startsWith(words: words) ? 0 : 1)
        }
        return (0...3).flatMap { ranked[$0] ?? [] }
    }
}
