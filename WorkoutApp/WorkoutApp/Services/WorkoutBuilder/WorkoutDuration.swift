//
//  WorkoutDuration.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutDuration
/// Estimates how long a workout takes, without a warm-up.
enum WorkoutDuration {

    // MARK: - Constants
    private static let secondsPerRep = 3
    /// Getting into position and putting the weight back.
    private static let secondsAroundSet = 10
    /// Going to the next exercise and setting it up, which is also the rest after the last set.
    static let secondsBetweenExercises = 90

    // MARK: - Methods
    static func seconds(sets: Int, reps: Int, restSeconds: Int, eachSide: Bool) -> Int {
        let set = (reps * secondsPerRep + secondsAroundSet) * (eachSide ? 2 : 1)
        return sets * set + max(sets - 1, 0) * restSeconds
    }

    /// For exercises one after another, each taking `exerciseSeconds`.
    static func seconds(ofWorkoutWith exerciseSeconds: [Int]) -> Int {
        exerciseSeconds.reduce(0, +) + max(exerciseSeconds.count - 1, 0) * secondsBetweenExercises
    }

    static func minutes(_ seconds: Int) -> Int {
        max(1, Int((Double(seconds) / 60).rounded()))
    }
}
