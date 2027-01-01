//
//  ExercisePickerViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Foundation
import Observation

// MARK: - ExercisePickerViewModel
@MainActor
@Observable
final class ExercisePickerViewModel {

    // MARK: - Purpose
    enum Purpose {
        /// Pick several, then add them.
        case add
        /// One exercise in place of another: the first tap picks it.
        case swap
    }

    // MARK: - Properties
    /// The user's own and the built-in exercises, with the search and filters.
    let list: ExerciseListModel
    /// What New Exercise is open for.
    var newExercise: NewExercise?
    /// The picked exercises, in the order they were picked. A search or filter keeps them.
    private(set) var selectedDefinitions: [ExerciseDefinition] = []

    let definitionIdsInWorkout: Set<String>
    let allowsRepeats: Bool
    let purpose: Purpose

    // MARK: - Computed Properties
    var title: String {
        purpose == .swap ? "All Exercises" : "Add Exercises"
    }

    var addButtonTitle: String {
        let count = selectedDefinitions.count
        return "Add \(count) \(count == 1 ? "Exercise" : "Exercises")"
    }

    // MARK: - Initializers
    init(
        libraryRepository: any UserExerciseLibraryRepositoryProtocol,
        catalogRepository: any ExerciseCatalogRepositoryProtocol,
        preferencesStore: any WorkoutPreferencesStoreProtocol,
        purpose: Purpose = .add,
        definitionIdsInWorkout: Set<String>,
        allowsRepeats: Bool = true
    ) {
        self.list = ExerciseListModel(
            style: .ranked,
            libraryRepository: libraryRepository,
            catalogRepository: catalogRepository,
            preferencesStore: preferencesStore
        )
        self.purpose = purpose
        self.definitionIdsInWorkout = definitionIdsInWorkout
        self.allowsRepeats = allowsRepeats
    }

    // MARK: - Public Methods
    func load() async {
        // Whatever did load shows; without either list, New Exercise is still there.
        try? await list.load()
    }

    func isSelected(_ definition: ExerciseDefinition) -> Bool {
        selectedDefinitions.contains { $0.id == definition.id }
    }

    func accessory(for definition: ExerciseDefinition) -> ExerciseRowView.Accessory {
        let isSelected = isSelected(definition)
        if !isSelected, definitionIdsInWorkout.contains(definition.id) {
            return .inWorkout
        }
        return purpose == .swap ? .swap : .selection(isSelected: isSelected)
    }

    func canPick(_ definition: ExerciseDefinition) -> Bool {
        allowsRepeats || !definitionIdsInWorkout.contains(definition.id)
    }

    func toggle(_ definition: ExerciseDefinition) {
        if isSelected(definition) {
            selectedDefinitions.removeAll { $0.id == definition.id }
        } else {
            selectedDefinitions.append(definition)
        }
    }

    func handleNewExerciseTapped() {
        newExercise = NewExercise()
    }

    func handleCreateTapped(name: String) {
        newExercise = NewExercise(name: name)
    }

    /// A newly created exercise comes back already selected.
    func handleCreated(_ definition: ExerciseDefinition) {
        if !isSelected(definition) {
            selectedDefinitions.append(definition)
        }
    }
}
