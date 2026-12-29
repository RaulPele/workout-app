//
//  ExerciseListEmptyState.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - ExerciseListEmptyState
/// Why the exercise list shows nothing, and what helps.
enum ExerciseListEmptyState: Equatable {
    /// "Yours" is chosen, and there are none.
    case noneOfYourOwn
    /// No exercise has this name.
    case noMatch(query: String)
    /// A filter hides everything. `count` exercises show with `wider`.
    case filteredOut(filter: ExerciseListFilter, wider: ExerciseListFilter, count: Int)

    // MARK: - Initializers
    /// For a filter that nothing in `items` matches.
    init(filter: ExerciseListFilter, items: [ExerciseListItem]) {
        if filter.query.isEmpty, filter.group == .yours, !items.contains(where: \.isYours) {
            self = .noneOfYourOwn
            return
        }

        var withAnyGroup = filter
        withAnyGroup.group = nil
        var withAnyEquipment = filter
        withAnyEquipment.equipment = .any
        var withBoth = withAnyGroup
        withBoth.equipment = .any
        // The smallest change that finds something. A search is for one exercise, whatever its muscle.
        let smallChanges = filter.query.isEmpty ? [withAnyEquipment, withAnyGroup] : [withAnyGroup, withAnyEquipment]
        for wider in smallChanges + [withBoth] {
            let count = wider.apply(to: items).count
            if count > 0 {
                self = .filteredOut(filter: filter, wider: wider, count: count)
                return
            }
        }
        self = filter.query.isEmpty ? .noneOfYourOwn : .noMatch(query: filter.query)
    }

    // MARK: - Properties
    var title: String {
        switch self {
        case .noneOfYourOwn: "None of your own yet"
        case .noMatch(let query): "No Results for “\(query)”"
        case .filteredOut(let filter, _, _):
            [
                filter.query.isEmpty ? "No exercises" : "No “\(filter.query)”",
                filter.group.map { "in \($0.title)" },
                filter.equipment == .any ? nil : "with \(filter.equipment.title)"
            ].compactMap(\.self).joined(separator: " ")
        }
    }

    var message: String {
        switch self {
        case .noneOfYourOwn: "Can't find an exercise in the list? Add it here, and it shows up everywhere."
        case .noMatch: "Check the spelling, or add it as your own."
        case .filteredOut(let filter, _, _) where filter.query.isEmpty: "Try another muscle or other equipment."
        case .filteredOut(_, _, let count): count == 1 ? "1 other exercise matches." : "\(count) other exercises match."
        }
    }

    var systemImage: String {
        self == .noneOfYourOwn ? "dumbbell" : "magnifyingglass"
    }

    var actionTitle: String {
        switch self {
        case .noneOfYourOwn: "New Exercise"
        case .noMatch(let query): "Create “\(Self.exerciseName(from: query))”"
        case .filteredOut(let filter, let wider, _):
            "\(filter.query.isEmpty ? "Show" : "Search") \(Self.whatChanges(from: filter, to: wider))"
        }
    }

    // MARK: - Methods
    /// "zercher carry" as the name of a new exercise: "Zercher carry".
    static func exerciseName(from query: String) -> String {
        query.prefix(1).uppercased() + query.dropFirst()
    }

    // MARK: - Private Methods
    private static func whatChanges(from filter: ExerciseListFilter, to wider: ExerciseListFilter) -> String {
        if wider.group == filter.group { return "Any Equipment" }
        return wider.equipment == filter.equipment && filter.group != .yours ? "All Muscles" : "All Exercises"
    }
}
