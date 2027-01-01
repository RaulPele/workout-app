//
//  SuggestWorkoutViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation
import Observation

// MARK: - SuggestWorkoutViewModel
/// The choices behind a suggested workout. Each change asks for a suggestion, so the screen can say what's
/// wrong before the user asks, and Suggest Workout opens exactly that one.
@MainActor
@Observable
final class SuggestWorkoutViewModel {

    // MARK: - Properties
    /// Without Neck: only a few exercises train it, and none of them are suggested.
    static let muscleChoices = MuscleGroup.allCases
        .filter { $0 != .neck }
        .sorted { $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending }

    var path: [SuggestWorkoutRoute] = []
    var errorMessage: String?
    /// Only the first time.
    private(set) var isAskingForEquipment: Bool
    private(set) var choices: WorkoutChoices {
        didSet {
            if choices != oldValue { updateSuggestion() }
        }
    }
    private(set) var equipment: AvailableEquipment
    /// `nil` until the exercises have loaded.
    private(set) var suggestion: WorkoutSuggestion?
    /// The editor `SuggestWorkoutRoute.result` shows.
    private(set) var resultEditor: WorkoutTemplateEditorViewModel?

    /// What to go back to when no muscles are picked anymore.
    @ObservationIgnored private var readyMadeFocus: WorkoutFocus = .fullBody
    @ObservationIgnored private var suggester: WorkoutSuggester?
    @ObservationIgnored private let workoutRepository: any WorkoutRepository
    @ObservationIgnored private let catalogRepository: any ExerciseCatalogRepositoryProtocol
    @ObservationIgnored private let preferencesStore: any WorkoutPreferencesStoreProtocol

    // MARK: - Computed Properties
    var pickedMuscles: [MuscleGroup] {
        if case .muscles(let muscles) = choices.focus { return muscles }
        return []
    }

    /// "Choose Muscles", or the ones that are chosen.
    var musclesTitle: String {
        switch pickedMuscles.count {
        case 0: "Choose Muscles"
        case 1...3: choices.focus.title
        default: "\(pickedMuscles.count) Muscles"
        }
    }

    var avoidSummary: String {
        let avoided = WorkoutAvoidance.allCases.filter(choices.avoiding.contains)
        return avoided.isEmpty ? "Nothing" : avoided.map(\.displayName).shortened(to: 2)
    }

    var notice: SuggestWorkoutNotice? {
        suggestion.flatMap { SuggestWorkoutNotice(suggestion: $0, choices: choices) }
    }

    var canSuggest: Bool {
        suggestion?.suggestedWorkout != nil
    }

    // MARK: - Initializers
    init(
        workoutRepository: any WorkoutRepository,
        catalogRepository: any ExerciseCatalogRepositoryProtocol,
        preferencesStore: any WorkoutPreferencesStoreProtocol
    ) {
        self.workoutRepository = workoutRepository
        self.catalogRepository = catalogRepository
        self.preferencesStore = preferencesStore
        let preferences = preferencesStore.preferences
        self.equipment = preferences.equipment ?? AvailableEquipment()
        self.isAskingForEquipment = preferences.equipment == nil
        self.choices = preferences.choices
    }

    // MARK: - Loading
    func load() async {
        guard suggester == nil else { return }
        do {
            suggester = WorkoutSuggester(catalog: try await catalogRepository.catalog())
            updateSuggestion()
        } catch {
            errorMessage = "The exercises couldn't be loaded. Close this and try again."
        }
    }

    // MARK: - Event Handlers
    func handleContinueTapped() {
        isAskingForEquipment = false
        savePreferences()
    }

    func handleFocusTapped(_ focus: WorkoutFocus) {
        readyMadeFocus = focus
        choices.focus = focus
    }

    func handleMuscleTapped(_ muscle: MuscleGroup) {
        var muscles = pickedMuscles
        if let index = muscles.firstIndex(of: muscle) {
            muscles.remove(at: index)
        } else {
            muscles.append(muscle)
        }
        choices.focus = muscles.isEmpty ? readyMadeFocus : .muscles(muscles)
    }

    func handleMinutesTapped(_ minutes: Int) {
        choices.minutes = minutes
        savePreferences()
    }

    func handleGoalTapped(_ goal: WorkoutGoal) {
        choices.goal = goal
        savePreferences()
    }

    func handleEquipmentKindTapped(_ kind: AvailableEquipment.Kind) {
        equipment.kind = kind
        applyEquipment()
    }

    func handleEquipmentTapped(_ item: TrainingEquipment) {
        equipment.picks.formSymmetricDifference([item])
        applyEquipment()
    }

    func handleAvoidanceTapped(_ avoidance: WorkoutAvoidance) {
        choices.avoiding.formSymmetricDifference([avoidance])
        savePreferences()
    }

    func handleNoticeActionTapped(_ action: SuggestWorkoutNotice.Action) {
        switch action {
        case .changeEquipment: open(.equipment)
        case .changeAvoid: open(.avoid)
        }
    }

    /// Once, also when a double tap asks twice.
    func open(_ route: SuggestWorkoutRoute) {
        guard path.isEmpty else { return }
        path.append(route)
    }

    func handleSuggestTapped() {
        guard let suggester, let suggested = suggestion?.suggestedWorkout, path.isEmpty else { return }
        resultEditor = WorkoutTemplateEditorViewModel(
            workoutRepository: workoutRepository,
            source: .prefilled(
                suggested.workout,
                suggestion: WorkoutEditorSuggestion(
                    suggester: suggester,
                    choices: choices,
                    hasShorterRests: suggested.hasShorterRests
                )
            )
        )
        open(.result)
    }

    // MARK: - Private Methods
    private func applyEquipment() {
        choices.equipment = equipment.equipment
        savePreferences()
    }

    private func savePreferences() {
        // Until Continue, the answer isn't one yet.
        guard !isAskingForEquipment else { return }
        preferencesStore.preferences = WorkoutPreferences(
            equipment: equipment,
            minutes: choices.minutes,
            goal: choices.goal,
            avoiding: choices.avoiding
        )
    }

    private func updateSuggestion() {
        suggestion = suggester?.suggestion(for: choices)
    }
}
