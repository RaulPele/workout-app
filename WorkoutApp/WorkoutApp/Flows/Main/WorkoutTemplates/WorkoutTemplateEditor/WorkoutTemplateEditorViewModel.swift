//
//  WorkoutTemplateEditorViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Combine
import Foundation
import Observation
import SwiftUI

// MARK: - WorkoutTemplateEditorViewModel
@MainActor
@Observable
final class WorkoutTemplateEditorViewModel {

    // MARK: - Properties
    var name: String
    var exercises: [ExerciseDraft]
    var expandedExerciseId: UUID?
    var isPickerPresented = false
    /// The remote catalog picker brings its own navigation stack, so it still opens as a sheet.
    var isCatalogPickerPresented = false
    /// The exercise Swap Exercise is open for.
    var swappedExercise: ExerciseDraft?
    var isConfirmingReplacement = false
    var errorMessage: String?
    private(set) var isSaving = false
    private(set) var otherWorkoutNames: [String] = []

    let isEditing: Bool
    /// It opens without a name, so the keyboard comes up right away.
    let needsName: Bool
    /// Set for a suggested workout.
    private(set) var suggestion: WorkoutEditorSuggestion?
    /// What another suggestion came back with, when that was what the workout had already.
    private var lastSuggestionIds: Set<String>?
    private var initialName: String
    private var initialExercises: [ExerciseDraft]
    /// The name a prefilled workout came with, before it got a number.
    @ObservationIgnored private let prefilledName: String?
    /// The workout that's edited, the one a session's plan came from, or a new one.
    @ObservationIgnored private let workoutId: UUID
    @ObservationIgnored private let workoutRepository: any WorkoutRepository
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    /// Another suggestion came back with the same exercises: nothing else fits.
    var isOutOfSuggestions: Bool {
        lastSuggestionIds == definitionIdsInWorkout
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isDuplicateName: Bool {
        otherWorkoutNames.contains {
            $0.compare(trimmedName, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
    }

    var nameMessage: String? {
        isDuplicateName ? "You already have a workout called \(trimmedName)." : nil
    }

    /// What's still missing before the workout can be saved.
    var requirementMessage: String? {
        if exercises.isEmpty {
            return "Add at least one exercise to save this workout."
        }
        if trimmedName.isEmpty {
            return "Name your workout to save it."
        }
        return nil
    }

    /// The line under the exercises: what's still missing or what a short suggestion leaves out, else a
    /// reorder tip once there are two exercises to reorder.
    var footnote: String? {
        if let requirementMessage {
            return requirementMessage
        }
        if let suggestion, suggestion.hasShorterRests, !hasChangedExercises {
            return "\(suggestion.choices.minutes) minutes fits \(exercises.count) \(exercises.count == 1 ? "exercise" : "exercises") "
                + "with shorter rests. Warm up first: it isn't counted."
        }
        if exercises.count >= 2 {
            return "Drag the handles to reorder. Your Watch gets the changes when you save."
        }
        return nil
    }

    var hasChanges: Bool {
        trimmedName != initialName || hasChangedExercises
    }

    private var hasChangedExercises: Bool {
        exercises != initialExercises
    }

    var canSave: Bool {
        !trimmedName.isEmpty && !exercises.isEmpty && !isDuplicateName && !isSaving && (!isEditing || hasChanges)
    }

    var title: String {
        isEditing ? "Edit Workout" : "New Workout"
    }

    var exercisesSubtitle: String? {
        guard !exercises.isEmpty else { return nil }
        let totalSets = exercises.reduce(0) { $0 + $1.sets }
        let summary = "\(exercises.count) \(exercises.count == 1 ? "exercise" : "exercises") · \(totalSets) \(totalSets == 1 ? "set" : "sets")"
        guard let suggestion else { return summary }
        let minutes = suggestion.suggester.estimatedMinutes(of: exercises.map(\.exercise))
        return "\(summary) · about \(minutes.roundedToFive) min"
    }

    var definitionIdsInWorkout: Set<String> {
        Set(exercises.map(\.definition.id))
    }

    // MARK: - Initializers
    init(workoutRepository: any WorkoutRepository, source: WorkoutEditorSource = .empty) {
        let workout = source.workout
        self.workoutRepository = workoutRepository
        self.workoutId = workout?.id ?? UUID()
        self.isEditing = if case .saved = source { true } else { false }
        self.suggestion = source.suggestion
        self.needsName = source.needsName
        self.prefilledName = if case .prefilled(let workout, _) = source { workout.name } else { nil }
        let name = source.needsName ? "" : workout?.name ?? ""
        self.name = name
        self.initialName = name
        let drafts = workout?.exercises.map(ExerciseDraft.init(exercise:)) ?? []
        self.exercises = drafts
        self.initialExercises = drafts
        subscribeToWorkouts()
    }

    // MARK: - Exercises
    func handleAddExercisesTapped() {
        if FeatureFlags.useRemoteExerciseCatalog {
            isCatalogPickerPresented = true
        } else {
            isPickerPresented = true
        }
    }

    /// The exercise's 1-based number in the workout.
    func position(of id: UUID) -> Int {
        (exercises.firstIndex { $0.id == id } ?? 0) + 1
    }

    func toggleExpanded(_ id: UUID) {
        withAnimation(.snappy) {
            expandedExerciseId = expandedExerciseId == id ? nil : id
        }
    }

    func remove(_ id: UUID) {
        withAnimation(.snappy) {
            exercises.removeAll { $0.id == id }
            if expandedExerciseId == id {
                expandedExerciseId = nil
            }
        }
    }

    func move(from sourceIndex: Int, to destinationIndex: Int) {
        withAnimation(.spring(duration: 0.3)) {
            exercises.move(
                fromOffsets: IndexSet(integer: sourceIndex),
                toOffset: destinationIndex > sourceIndex ? destinationIndex + 1 : destinationIndex
            )
        }
    }

    func add(_ definitions: [ExerciseDefinition]) {
        withAnimation(.snappy) {
            exercises.append(contentsOf: definitions.map(ExerciseDraft.init(definition:)))
        }
    }

    /// Used by the remote catalog picker (behind `FeatureFlags.useRemoteExerciseCatalog`).
    func add(_ exercise: Exercise) {
        withAnimation(.snappy) {
            exercises.append(ExerciseDraft(exercise: exercise))
        }
    }

    // MARK: - Swapping
    func handleSwapTapped(_ id: UUID) {
        swappedExercise = exercises.first { $0.id == id }
    }

    /// Sets, reps and rest stay the same.
    func swapExercise(for definition: ExerciseDefinition) {
        guard let swapped = swappedExercise,
              let index = exercises.firstIndex(where: { $0.id == swapped.id }) else { return }
        let replacement = exercises[index].swapped(for: definition)
        exercises[index] = replacement
        if expandedExerciseId == swapped.id {
            expandedExerciseId = replacement.id
        }
        swappedExercise = nil
    }

    // MARK: - Suggesting Another
    func handleSuggestAnotherTapped() {
        if hasChangedExercises {
            isConfirmingReplacement = true
        } else {
            suggestAnother()
        }
    }

    /// Other exercises for the same choices. A name the user typed stays.
    func suggestAnother() {
        guard var suggestion else { return }
        let current = Workout(id: UUID(), name: trimmedName, exercises: exercises.map(\.exercise))
        guard let next = suggestion.suggester
            .suggestion(for: suggestion.choices, replacing: current).suggestedWorkout else { return }

        let nextIds = Set(next.workout.exercises.map(\.definition.id))
        lastSuggestionIds = nextIds == definitionIdsInWorkout ? nextIds : nil
        suggestion.hasShorterRests = next.hasShorterRests
        self.suggestion = suggestion
        let drafts = next.workout.exercises.map(ExerciseDraft.init(exercise:))
        withAnimation(.snappy) {
            expandedExerciseId = nil
            exercises = drafts
            initialExercises = drafts
        }
    }

    // MARK: - Saving
    /// Saves the workout, and returns it on success.
    func save() async -> Workout? {
        guard canSave else { return nil }
        isSaving = true
        defer { isSaving = false }

        let workout = Workout(
            id: workoutId,
            name: trimmedName,
            exercises: exercises.map(\.exercise)
        )

        do {
            try await workoutRepository.save(entity: workout)
            return workout
        } catch {
            errorMessage = "Your workout couldn't be saved. Try again."
            return nil
        }
    }

    // MARK: - Private Methods
    private func subscribeToWorkouts() {
        workoutRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self, workoutId] workouts in
                self?.otherWorkoutNames = workouts
                    .filter { $0.id != workoutId }
                    .map(\.name)
                self?.numberSuggestedName()
            }
            .store(in: &cancellables)
    }

    /// A filled-in name that's taken gets a number, unless the user changed it already.
    private func numberSuggestedName() {
        guard let prefilledName, name == initialName else { return }
        initialName = Workout.freeName(prefilledName, existingNames: otherWorkoutNames)
        name = initialName
    }
}
