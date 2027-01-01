//
//  ExerciseSwapViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation
import Observation

// MARK: - ExerciseSwapViewModel
@MainActor
@Observable
final class ExerciseSwapViewModel {

    // MARK: - Properties
    let exercise: Exercise
    let definitionIdsInWorkout: Set<String>
    /// Best first.
    private(set) var matches: [ExerciseDefinition] = []
    private(set) var hasLoaded = false
    var isShowingAll = false
    private(set) var showsAllMatches = false

    /// How many matches show before "See all", so "All Exercises" stays in reach.
    private static let shownMatchesLimit = 5

    @ObservationIgnored private let workoutExercises: [Exercise]
    @ObservationIgnored private let choices: WorkoutChoices
    @ObservationIgnored private let catalogRepository: any ExerciseCatalogRepositoryProtocol
    @ObservationIgnored private let list: ExerciseListModel

    // MARK: - Computed Properties
    /// Every exercise there is, with the user's own. `nil` when they couldn't be loaded.
    var exerciseCount: Int? {
        list.items.isEmpty ? nil : list.items.count
    }

    var shownMatches: [ExerciseDefinition] {
        hidesMatches ? Array(matches.prefix(Self.shownMatchesLimit)) : matches
    }

    private var hidesMatches: Bool {
        // A row that says there's one more would take that one's place.
        !showsAllMatches && matches.count > Self.shownMatchesLimit + 1
    }

    var matchesSubtitle: String {
        choices.equipment == .fullGym ? "Same muscles" : "Same muscles, your equipment"
    }

    // MARK: - Initializers
    init(
        exercise: Exercise,
        workoutExercises: [Exercise],
        choices: WorkoutChoices,
        libraryRepository: any UserExerciseLibraryRepositoryProtocol,
        catalogRepository: any ExerciseCatalogRepositoryProtocol,
        preferencesStore: any WorkoutPreferencesStoreProtocol
    ) {
        self.exercise = exercise
        self.workoutExercises = workoutExercises
        self.definitionIdsInWorkout = Set(workoutExercises.map(\.definition.id))
        self.choices = choices
        self.catalogRepository = catalogRepository
        self.list = ExerciseListModel(
            style: .ranked,
            libraryRepository: libraryRepository,
            catalogRepository: catalogRepository,
            preferencesStore: preferencesStore
        )
    }

    // MARK: - Public Methods
    func handleSeeAllTapped() {
        showsAllMatches = true
    }

    func load() async {
        // Without the exercises, there's still "All Exercises".
        if let catalog = try? await catalogRepository.catalog() {
            matches = WorkoutSuggester(catalog: catalog).alternatives(to: exercise, in: workoutExercises, for: choices)
        }
        hasLoaded = true
        try? await list.load()
    }
}
