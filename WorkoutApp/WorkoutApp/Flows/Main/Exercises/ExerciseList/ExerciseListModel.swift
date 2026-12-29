//
//  ExerciseListModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - ExerciseListModel
/// The user's own and the built-in exercises as one list, with its search and filters. The exercise picker's
/// and the Exercises tab's view models each have one.
///
/// What's shown is worked out once per change, not on every redraw: there are almost 900 exercises.
@MainActor
@Observable
final class ExerciseListModel {

    // MARK: - Style
    enum Style {
        /// Known exercises first, then the rest.
        case ranked
        /// A section per muscle, until the list is searched or filtered to a group.
        case byMuscle
    }

    // MARK: - Properties
    var filter = ExerciseListFilter() {
        didSet {
            if filter != oldValue { updateSections() }
        }
    }

    private(set) var items: [ExerciseListItem] = []
    private(set) var sections: [ExerciseListSection] = []
    /// How many exercises the filter leaves, also the ones behind "See all".
    private(set) var count = 0
    /// `nil` while there's something to show, or nothing has loaded yet.
    private(set) var emptyState: ExerciseListEmptyState?
    private(set) var hasLoaded = false
    /// What the user said they have for suggested workouts. `nil` until they've been asked.
    private(set) var myEquipment: Set<TrainingEquipment>?

    /// Called after `items` changed.
    @ObservationIgnored var onItemsChanged: () -> Void = {}

    @ObservationIgnored private let style: Style
    @ObservationIgnored private let libraryRepository: any UserExerciseLibraryRepositoryProtocol
    @ObservationIgnored private let catalogRepository: any ExerciseCatalogRepositoryProtocol
    @ObservationIgnored private let preferencesStore: any WorkoutPreferencesStoreProtocol
    @ObservationIgnored private var ownDefinitions: [ExerciseDefinition] = []
    @ObservationIgnored private var catalog: ExerciseCatalog?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    /// "892 exercises".
    var countText: String {
        "\(count.formatted()) \(count == 1 ? "exercise" : "exercises")"
    }

    /// The count and the equipment menu, unless neither helps: no exercise has the name, or there are none.
    var showsCountAndEquipment: Bool {
        switch emptyState {
        case nil: hasLoaded
        case .filteredOut: true
        case .noneOfYourOwn, .noMatch: false
        }
    }

    // MARK: - Initializers
    init(
        style: Style,
        libraryRepository: any UserExerciseLibraryRepositoryProtocol,
        catalogRepository: any ExerciseCatalogRepositoryProtocol,
        preferencesStore: any WorkoutPreferencesStoreProtocol
    ) {
        self.style = style
        self.libraryRepository = libraryRepository
        self.catalogRepository = catalogRepository
        self.preferencesStore = preferencesStore
        subscribeToLibrary()
    }

    // MARK: - Public Methods
    /// Loads both lists. If one fails, the other still shows.
    func load() async throws {
        updateMyEquipment()
        let own = await Result { try await libraryRepository.loadData() }
        let builtIn = await Result { try await catalogRepository.catalog() }
        catalog = (try? builtIn.get()) ?? catalog
        hasLoaded = true
        updateItems()

        try own.get()
        _ = try builtIn.get()
    }

    // MARK: - Private Methods
    private func subscribeToLibrary() {
        libraryRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] definitions in
                self?.ownDefinitions = definitions
                self?.updateItems()
            }
            .store(in: &cancellables)
    }

    /// It can have changed since the last time the list appeared.
    private func updateMyEquipment() {
        myEquipment = preferencesStore.preferences.equipment?.equipment
        if case .mine = filter.equipment {
            filter.equipment = myEquipment.map(ExerciseListEquipment.mine) ?? .any
        }
    }

    private func updateItems() {
        // Both at once, rather than the user's own first and the rest a moment later.
        guard hasLoaded else { return }
        let updated = ExerciseListItem.all(own: ownDefinitions, catalog: catalog)
        guard updated != items || updated.isEmpty else { return }
        items = updated
        updateSections()
        onItemsChanged()
    }

    private func updateSections() {
        guard hasLoaded else { return }
        let matches = filter.apply(to: items)
        count = matches.count
        sections = style == .byMuscle && filter.query.isEmpty && filter.group == nil
            ? ExerciseListSection.byMuscle(matches)
            : ExerciseListSection.ranked(matches, filter: filter)
        emptyState = matches.isEmpty ? ExerciseListEmptyState(filter: filter, items: items) : nil
    }
}

// MARK: - Result + async
private extension Result where Failure == any Error {
    init(catching body: () async throws -> Success) async {
        do {
            self = .success(try await body())
        } catch {
            self = .failure(error)
        }
    }
}
