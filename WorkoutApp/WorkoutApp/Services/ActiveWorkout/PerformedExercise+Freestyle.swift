//
//  PerformedExercise+Freestyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import Foundation

// MARK: - PerformedExercise Freestyle
extension PerformedExercise {
    /// The number of reps done most often, the higher one on a tie: 8 for 8, 8, 7, 6. `nil` without sets.
    var mostFrequentReps: Int? {
        Dictionary(grouping: sets, by: \.reps)
            .max { ($0.value.count, $0.key) < ($1.value.count, $1.key) }?
            .key
    }

    /// The same sets, with a plan that asks for exactly what was done: 8, 8, 7, 6 becomes 4 × 8.
    var plannedAsLogged: PerformedExercise {
        guard let reps = mostFrequentReps else { return self }
        let target = ExerciseSet(id: exercise.setData.id, reps: reps)
        return PerformedExercise(
            id: id,
            exercise: Exercise(
                id: exercise.id,
                definition: exercise.definition,
                numberOfSets: sets.count,
                setData: target,
                restBetweenSets: exercise.restBetweenSets
            ),
            sets: sets.map {
                PerformedSet(id: $0.id, set: target, reps: $0.reps, weight: $0.weight, restTime: $0.restTime)
            }
        )
    }
}
