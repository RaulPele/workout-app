//
//  SaveAsWorkoutViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Combine
import Foundation
import Observation
import SwiftUI

// MARK: - SaveAsWorkoutViewModel
/// The "Save as workout" card of a session: whether there's a workout with the ID of its plan. The new workout
/// keeps that ID, so the session counts as the first time it was done.
@MainActor
@Observable
final class SaveAsWorkoutViewModel {

    // MARK: - State
    enum State: Equatable {
        /// No workout has the plan's ID: it was freestyle, or the workout was deleted.
        case unsaved
        /// It was saved while the screen was open.
        case saved(name: String)
    }

    // MARK: - Properties
    /// What the workout is made from.
    let plan: Workout
    /// `nil` while there's nothing to offer, because the workout exists already.
    private(set) var state: State?

    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    /// "Keep these 4 exercises to do again."
    var message: String {
        let count = plan.exercises.count
        return count == 1 ? "Keep this exercise to do again." : "Keep these \(count) exercises to do again."
    }

    // MARK: - Initializers
    /// `nil` when the session's plan has no exercises to keep.
    init?(session: WorkoutSession, workoutRepository: any WorkoutRepository) {
        guard !session.workoutTemplate.exercises.isEmpty else { return nil }
        self.plan = session.workoutTemplate
        workoutRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] workouts in
                self?.apply(workouts)
            }
            .store(in: &cancellables)
    }

    // MARK: - Private Methods
    private func apply(_ workouts: [Workout]) {
        let updated: State? = if let workout = workouts.first(where: { $0.id == plan.id }) {
            state == nil ? nil : .saved(name: workout.name)
        } else {
            .unsaved
        }
        guard updated != state else { return }
        // It's part of the screen when that opens, and only changes with an animation later.
        withAnimation(state == nil ? nil : .snappy) {
            state = updated
        }
    }
}
