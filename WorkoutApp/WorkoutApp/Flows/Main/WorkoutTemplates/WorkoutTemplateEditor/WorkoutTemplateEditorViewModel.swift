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
    var errorMessage: String?
    private(set) var isSaving = false
    private(set) var otherWorkoutNames: [String] = []

    let isEditing: Bool
    /// It opens without a name, so the keyboard comes up right away.
    let needsName: Bool

    /// The workout that's edited, the one a session's plan came from, or a new one.
    @ObservationIgnored private let workoutId: UUID
    @ObservationIgnored private let initialName: String
    @ObservationIgnored private let initialExercises: [ExerciseDraft]
    @ObservationIgnored private let workoutRepository: any WorkoutRepository
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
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

    /// The line under the exercises: what's still missing, else a reorder tip once there are
    /// two exercises to reorder.
    var footnote: String? {
        if let requirementMessage {
            return requirementMessage
        }
        if exercises.count >= 2 {
            return "Drag the handles to reorder. Your Watch gets the changes when you save."
        }
        return nil
    }

    var hasChanges: Bool {
        trimmedName != initialName || exercises != initialExercises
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
        return "\(exercises.count) \(exercises.count == 1 ? "exercise" : "exercises") · \(totalSets) \(totalSets == 1 ? "set" : "sets")"
    }

    var definitionIdsInWorkout: Set<String> {
        Set(exercises.map(\.definition.id))
    }

    // MARK: - Initializers
    /// - Parameters:
    ///   - workout: The workout to edit.
    ///   - plan: A session's plan, to make a new workout from. The workout keeps its ID, so its history is there
    ///     from the start. A freestyle plan still needs a name.
    init(workoutRepository: any WorkoutRepository, workout: Workout? = nil, plan: Workout? = nil) {
        let source = workout ?? plan
        let needsName = workout == nil && plan?.isFreestylePlan != false
        let name = needsName ? "" : source?.name ?? ""
        self.workoutRepository = workoutRepository
        self.workoutId = source?.id ?? UUID()
        self.isEditing = workout != nil
        self.name = name
        self.initialName = name
        self.needsName = needsName
        let drafts = source?.exercises.map(ExerciseDraft.init(exercise:)) ?? []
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

    // MARK: - Saving
    /// Saves the workout. Returns `true` on success.
    func save() async -> Bool {
        guard canSave else { return false }
        isSaving = true
        defer { isSaving = false }

        let workout = Workout(
            id: workoutId,
            name: trimmedName,
            exercises: exercises.map(\.exercise)
        )

        do {
            try await workoutRepository.save(entity: workout)
            return true
        } catch {
            errorMessage = "Your workout couldn't be saved. Try again."
            return false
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
            }
            .store(in: &cancellables)
    }
}
