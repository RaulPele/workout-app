//
//  ExerciseLibraryViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Combine
import Foundation
import Observation

// MARK: - ExerciseLibraryViewModel
@MainActor
@Observable
final class ExerciseLibraryViewModel {

    // MARK: - Editor
    enum Editor: Identifiable {
        case create(NewExercise)
        case edit(ExerciseDefinition)

        var id: String {
            switch self {
            case .create(let newExercise): "create-\(newExercise.id)"
            case .edit(let definition): "edit-\(definition.id)"
            }
        }

        var definition: ExerciseDefinition? {
            if case .edit(let definition) = self { return definition }
            return nil
        }

        /// Filled in for a new exercise.
        var newName: String {
            if case .create(let newExercise) = self { return newExercise.name }
            return ""
        }
    }

    // MARK: - Properties
    /// The user's own and the built-in exercises, with the search and filters.
    let list: ExerciseListModel
    var activeEditor: Editor?
    var pendingDeletion: ExerciseDefinition?
    var errorMessage: String?
    /// Goes up with each deletion, for its haptic.
    private(set) var deletionCount = 0
    /// The exercises done most lately, newest first, from the stats engine.
    private(set) var recentlyTrained: [RecentlyTrainedExercise] = []

    /// How many rows "Recently trained" shows.
    static let recentlyTrainedLimit = 3

    @ObservationIgnored private let libraryRepository: any UserExerciseLibraryRepositoryProtocol
    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored weak var navigationManager: ExercisesNavigationManager?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    /// "Recently trained" is about recency, not matching, so it steps aside while searching or filtering.
    var showsRecentlyTrained: Bool {
        !recentlyTrained.isEmpty && !list.filter.isActive
    }

    // MARK: - Initializers
    init(
        libraryRepository: any UserExerciseLibraryRepositoryProtocol,
        catalogRepository: any ExerciseCatalogRepositoryProtocol,
        preferencesStore: any WorkoutPreferencesStoreProtocol,
        statsService: any WorkoutStatsServiceProtocol,
        navigationManager: ExercisesNavigationManager
    ) {
        self.libraryRepository = libraryRepository
        self.statsService = statsService
        self.navigationManager = navigationManager
        self.list = ExerciseListModel(
            style: .byMuscle,
            libraryRepository: libraryRepository,
            catalogRepository: catalogRepository,
            preferencesStore: preferencesStore
        )
        list.onItemsChanged = { [weak self] in self?.updateRecentlyTrained() }
        subscribeToStats()
    }

    // MARK: - Public Methods
    /// Loads the exercises, and the sessions if no other tab has yet (local reads; nothing syncs).
    func load() async {
        do {
            try await list.load()
        } catch {
            errorMessage = "Your exercises couldn't be loaded. Pull to try again."
        }

        if stats == nil {
            // Without sessions there's just no "Recently trained", so a failure stays quiet.
            try? await statsService.loadData()
        }
    }

    func handleNewExerciseTapped() {
        activeEditor = .create(NewExercise())
    }

    func handleCreateTapped(name: String) {
        activeEditor = .create(NewExercise(name: name))
    }

    func handleSeeAllTapped(_ muscle: MuscleGroup) {
        list.filter.group = .muscle(muscle)
    }

    /// Opens the exercise's detail: its progress, with Edit in the toolbar.
    func handleExerciseTapped(_ definition: ExerciseDefinition) {
        navigationManager?.push(ExerciseDetailRoute(definition: definition))
    }

    /// Edit from a row's context menu goes straight to the editor.
    func handleEditTapped(_ definition: ExerciseDefinition) {
        activeEditor = .edit(definition)
    }

    func handleDeleteTapped(_ definition: ExerciseDefinition) {
        pendingDeletion = definition
    }

    func confirmDeletion() {
        guard let definition = pendingDeletion else { return }
        pendingDeletion = nil
        Task {
            do {
                try await libraryRepository.delete(entity: definition)
                deletionCount += 1
            } catch {
                errorMessage = "\(definition.name) couldn't be deleted. Try again."
            }
        }
    }

    // MARK: - Private Methods
    /// A finished session reorders "Recently trained" while the library is open.
    private func subscribeToStats() {
        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.stats = stats
                self?.updateRecentlyTrained()
            }
            .store(in: &cancellables)
    }

    /// Each row shows and opens the list's own exercise when it has one with the same key, so exercises keyed
    /// by name (legacy ones, or the user's own with no muscles and no equipment) open the exercise the user
    /// sees in the list.
    private func updateRecentlyTrained() {
        guard let stats, list.hasLoaded else { return }
        let recent = stats.exerciseHistories.prefix(Self.recentlyTrainedLimit)
        let updated = recent.map { history in
            RecentlyTrainedExercise(history: history, item: list.items.first { ExerciseKey($0.definition) == history.key })
        }
        if updated != recentlyTrained {
            recentlyTrained = updated
        }
    }
}
