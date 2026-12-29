//
//  ExerciseListSection.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - ExerciseListSection
/// A card of exercises in the list, with an optional title above it.
struct ExerciseListSection: Identifiable {

    // MARK: - SeeAll
    /// The last row of a section that shows only some of a muscle's exercises.
    struct SeeAll: Hashable {
        let muscle: MuscleGroup
        let count: Int
    }

    // MARK: - Properties
    let id: String
    var title: String?
    let items: [ExerciseListItem]
    /// The muscle in the title, which the rows don't repeat.
    var muscle: MuscleGroup?
    var seeAll: SeeAll?

    /// How many exercises a muscle's section shows before "See all".
    private static let limit = 5

    // MARK: - Making Sections
    /// "Yours and well known", then the rest. A search is one card, best match first, and so are the user's own.
    static func ranked(_ items: [ExerciseListItem], filter: ExerciseListFilter) -> [ExerciseListSection] {
        guard !items.isEmpty else { return [] }
        guard filter.query.isEmpty, filter.group != .yours else {
            return [ExerciseListSection(id: "results", items: items)]
        }

        let top = items.filter(\.isInTopSection)
        let rest = items.filter { !$0.isInTopSection }
        let restTitle = if case .muscle(let muscle) = filter.group {
            "More \(muscle.displayName) exercises"
        } else {
            "More exercises"
        }
        return [
            ExerciseListSection(id: "top", title: "Yours and well known", items: top),
            ExerciseListSection(id: "more", title: top.isEmpty ? nil : restTitle, items: rest)
        ].filter { !$0.items.isEmpty }
    }

    /// A section per muscle with a few exercises each: the user's own, then well-known ones, then others.
    static func byMuscle(_ items: [ExerciseListItem]) -> [ExerciseListSection] {
        let itemsByMuscle = Dictionary(grouping: items) { $0.definition.primaryMuscles.first }
        var sections = MuscleGroup.allCases.compactMap { muscle -> ExerciseListSection? in
            guard let ofMuscle = itemsByMuscle[muscle] else { return nil }
            let shownIDs = Set(
                (ofMuscle.filter(\.isYours) + ofMuscle.filter(\.isWellKnown) + ofMuscle.filter { !$0.isInTopSection })
                    .prefix(limit)
                    .map(\.id)
            )
            // What the muscle's chip shows, which includes exercises listed under another main muscle.
            let count = items.count { $0.definition.primaryMuscles.contains(muscle) }
            return ExerciseListSection(
                id: muscle.rawValue,
                title: muscle.displayName,
                items: ofMuscle.filter { shownIDs.contains($0.id) },
                muscle: muscle,
                seeAll: count > shownIDs.count ? SeeAll(muscle: muscle, count: count) : nil
            )
        }
        if let others = itemsByMuscle[nil] {
            sections.append(ExerciseListSection(id: "other", title: "Other", items: others))
        }
        return sections
    }
}
