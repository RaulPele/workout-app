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
        case create
        case edit(ExerciseDefinition)

        var id: String {
            switch self {
            case .create: "create"
            case .edit(let definition): "edit-\(definition.id)"
            }
        }

        var definition: ExerciseDefinition? {
            if case .edit(let definition) = self { return definition }
            return nil
        }
    }

    // MARK: - Properties
    var searchText = ""
    var selectedMuscle: MuscleGroup?
    var activeEditor: Editor?
    var pendingDeletion: ExerciseDefinition?
    var errorMessage: String?
    /// Goes up with each deletion, for its haptic.
    private(set) var deletionCount = 0
    private(set) var definitions: [ExerciseDefinition] = []
    private(set) var hasLoaded = false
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
    /// Muscles that at least one exercise uses, for the filter bar.
    var availableMuscles: [MuscleGroup] {
        let used = Set(definitions.flatMap(\.primaryMuscles))
        return MuscleGroup.allCases.filter { used.contains($0) }
    }

    var sections: [ExerciseSection] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filtered = definitions.filter { definition in
            let matchesQuery = query.isEmpty || definition.name.localizedStandardContains(query)
            let matchesMuscle = selectedMuscle.map { definition.primaryMuscles.contains($0) } ?? true
            return matchesQuery && matchesMuscle
        }

        if let selectedMuscle {
            guard !filtered.isEmpty else { return [] }
            return [ExerciseSection(id: selectedMuscle.rawValue, title: selectedMuscle.displayName, definitions: filtered)]
        }
        return ExerciseSection.grouped(filtered)
    }

    var isLibraryEmpty: Bool {
        hasLoaded && definitions.isEmpty
    }

    /// "Recently trained" is about recency, not matching, so it steps aside while searching or
    /// filtering by muscle, and for an empty library, whose own empty state takes over.
    var showsRecentlyTrained: Bool {
        !recentlyTrained.isEmpty && !definitions.isEmpty && !isFiltering
    }

    private var isFiltering: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedMuscle != nil
    }

    /// Search and the muscle filter only show once there's something to search.
    var showsSearch: Bool {
        !definitions.isEmpty
    }

    /// The library has exercises, but none match the search and filter.
    var showsNoResults: Bool {
        hasLoaded && !definitions.isEmpty && sections.isEmpty
    }

    var noResultsTitle: String {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return query.isEmpty ? "No Results" : "No Results for “\(query)”"
    }

    // MARK: - Initializers
    init(
        libraryRepository: any UserExerciseLibraryRepositoryProtocol,
        statsService: any WorkoutStatsServiceProtocol,
        navigationManager: ExercisesNavigationManager
    ) {
        self.libraryRepository = libraryRepository
        self.statsService = statsService
        self.navigationManager = navigationManager
        subscribeToLibrary()
        subscribeToStats()
    }

    // MARK: - Public Methods
    /// Loads the library, and the sessions if no other tab has yet (local reads; nothing syncs).
    func load() async {
        do {
            try await libraryRepository.loadData()
        } catch {
            errorMessage = "Your exercises couldn't be loaded. Pull to try again."
        }
        hasLoaded = true

        if stats == nil {
            // Without sessions there's just no "Recently trained", so a failure stays quiet.
            try? await statsService.loadData()
        }
    }

    func handleNewExerciseTapped() {
        activeEditor = .create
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
    private func subscribeToLibrary() {
        libraryRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] definitions in
                self?.definitions = definitions
                self?.updateRecentlyTrained()
            }
            .store(in: &cancellables)
    }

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

    /// Each row shows and opens the library's own exercise when it has one with the same key, so
    /// exercises keyed by name (legacy ones, or library ones with no muscles and no equipment)
    /// open the exercise the user sees in the library.
    private func updateRecentlyTrained() {
        guard let stats else { return }
        let libraryByKey = Dictionary(
            definitions.map { (ExerciseKey($0), $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let updated = stats.exerciseHistories.prefix(Self.recentlyTrainedLimit).map { history in
            RecentlyTrainedExercise(history: history, libraryDefinition: libraryByKey[history.key])
        }
        if updated != recentlyTrained {
            recentlyTrained = updated
        }
    }
}
