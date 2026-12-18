//
//  SessionExerciseItem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - SessionExerciseItem
/// One exercise card in Session detail: its name and summary, the exercise to open, and its
/// sets. Identified by position, since a workout can list an exercise twice.
struct SessionExerciseItem: Identifiable, Equatable {

    // MARK: - Properties
    /// The exercise's position in the session, from 0.
    let id: Int
    /// What the header opens in Exercise detail.
    let definition: ExerciseDefinition
    let name: String
    /// "4 sets · 1,743 kg", or "3 of 4 sets · 1,232 kg" when it stopped short of the plan.
    let summary: String
    let sets: [SessionSetRow]

    // MARK: - Initializers
    /// `record` is the stats engine's view of this exercise in this session, for PR badges.
    init(index: Int, performedExercise: PerformedExercise, record: ExerciseSessionRecord?) {
        id = index
        definition = performedExercise.exercise.definition
        name = performedExercise.exercise.name
        summary = Self.summary(for: performedExercise)
        sets = SessionSetRow.rows(for: performedExercise.sets, record: record)
    }

    // MARK: - Private Methods
    private static func summary(for performedExercise: PerformedExercise) -> String {
        let logged = performedExercise.sets.count
        let planned = performedExercise.exercise.numberOfSets
        let sets = logged < planned
            ? "\(logged) of \(planned) sets"
            : "\(logged) \(logged == 1 ? "set" : "sets")"
        let volume = performedExercise.volume
        return volume > 0 ? "\(sets) · \(volume.volumeFormatted)" : sets
    }
}
