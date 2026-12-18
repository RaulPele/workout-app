//
//  ExerciseLastSet.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import Foundation

// MARK: - ExerciseLastSet
/// "Last 82.5 × 5" on a Workout detail exercise card: the exercise's best set in its latest
/// session, in any workout. "Last 12 reps" for a bodyweight set.
struct ExerciseLastSet: Equatable {

    // MARK: - Properties
    /// "Last 82.5 × 5", "Last 12 reps".
    let text: String
    /// "last time 82.5 kg, 5 reps".
    let spokenText: String

    // MARK: - Initializers
    /// `nil` when the exercise has never been done.
    init?(history: ExerciseHistory?) {
        guard let bestSet = history?.latestRecord.bestSet else { return nil }
        let reps = "\(bestSet.reps) \(bestSet.reps == 1 ? "rep" : "reps")"
        text = "Last \(bestSet.weightAndRepsText)"
        spokenText = bestSet.weight > 0
            ? "last time \(bestSet.weight.kilogramsFormatted), \(reps)"
            : "last time \(reps)"
    }
}
