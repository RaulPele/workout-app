//
//  ExerciseListItem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - ExerciseListItem
/// An exercise in the list of the user's own and the built-in ones.
struct ExerciseListItem: Identifiable, Hashable {

    // MARK: - Properties
    let definition: ExerciseDefinition
    /// One the user made, which they can edit and delete. Built-in ones can't be changed.
    let isYours: Bool
    /// Built-in and known by name to a regular gym-goer.
    let isWellKnown: Bool
    /// Every name it has, without spaces, hyphens and apostrophes: "pullup" finds "Pull-Up", "Pull Up" and
    /// "Pullups", and the keyboard's curly apostrophe finds "Farmer's Walk".
    private let searchableNames: String

    var id: String { definition.id }

    /// "Yours and well known" comes before the rest.
    var isInTopSection: Bool { isYours || isWellKnown }

    // MARK: - Initializers
    /// - Parameter originalName: What the data calls a built-in exercise that has a friendlier name.
    init(definition: ExerciseDefinition, isYours: Bool, isWellKnown: Bool = false, originalName: String? = nil) {
        self.definition = definition
        self.isYours = isYours
        self.isWellKnown = isWellKnown
        self.searchableNames = [definition.name, originalName]
            .compactMap(\.self)
            .map(Self.searchable)
            .joined(separator: "\n")
    }

    // MARK: - Searching
    /// The words to look for in the names, ready for `matches(words:)`.
    static func words(in query: String) -> [String] {
        query.split(whereSeparator: \.isWhitespace).map { searchable(String($0)) }.filter { !$0.isEmpty }
    }

    /// Whether every word is in one of the names, in any order.
    func matches(words: [String]) -> Bool {
        words.allSatisfy { searchableNames.localizedStandardContains($0) }
    }

    /// Whether the name starts with what was typed.
    func startsWith(words: [String]) -> Bool {
        searchableNames.range(
            of: words.joined(),
            options: [.anchored, .caseInsensitive, .diacriticInsensitive]
        ) != nil
    }

    // MARK: - Private Methods
    private static func searchable(_ text: String) -> String {
        text.filter { !$0.isWhitespace && !"-'\u{2019}".contains($0) }
    }
}

// MARK: - Building
extension ExerciseListItem {

    /// The user's own and the built-in exercises as one list, by name.
    static func all(own: [ExerciseDefinition], catalog: ExerciseCatalog?) -> [ExerciseListItem] {
        // An exercise the user has under a built-in one's id is theirs.
        let ownIDs = Set(own.map(\.id))
        let wellKnownIDs = Set(catalog?.wellKnownExercises.map(\.id) ?? [])
        let builtIn = (catalog?.exercises ?? []).filter { !ownIDs.contains($0.id) }.map { definition in
            ExerciseListItem(
                definition: definition,
                isYours: false,
                isWellKnown: wellKnownIDs.contains(definition.id),
                originalName: catalog?.originalNames[definition.id]
            )
        }
        return (own.map { ExerciseListItem(definition: $0, isYours: true) } + builtIn)
            .sorted { $0.definition.name.localizedStandardCompare($1.definition.name) == .orderedAscending }
    }
}
