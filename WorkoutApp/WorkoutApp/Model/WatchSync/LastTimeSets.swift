//
//  LastTimeSets.swift
//  WorkoutApp
//
//  Created by Raul Pele on 23.12.2026.
//

import Foundation

// MARK: - LastTimeSets
/// What was logged the last time each exercise was done. The Watch keeps no history, so the iPhone works
/// this out (`WorkoutStats.lastTimeSetsOfAllExercises()`) and sends it with the workouts.
struct LastTimeSets: Codable, Equatable, Sendable {

    // MARK: - Properties
    /// By `ExerciseKey.rawValue`, in the order they were logged.
    private let setsByExercise: [String: [LastTimeSet]]

    static let empty = LastTimeSets([:])

    // MARK: - Initializers
    init(_ setsByExercise: [ExerciseKey: [LastTimeSet]]) {
        self.setsByExercise = Dictionary(uniqueKeysWithValues: setsByExercise.map { ($0.key.rawValue, $0.value) })
    }

    // MARK: - Public Methods
    /// Last time's set with this number, counting from 1, or its last one when it had fewer. `nil` when the
    /// exercise is new.
    func set(_ number: Int, of exercise: Exercise) -> LastTimeSet? {
        guard let sets = setsByExercise[exercise.key.rawValue], !sets.isEmpty else { return nil }
        return sets[min(max(number, 1), sets.count) - 1]
    }

    /// The weight to start logging a set at: last time's for the same set. Once a set was done at another
    /// weight than last time, the next ones start at that instead, so going heavier isn't undone.
    ///
    /// - Parameters:
    ///   - loggedWeight: The weight of the set before it, or `nil` for the exercise's first set.
    ///   - step: What logged weights are rounded to.
    func startingWeight(forSet number: Int, of exercise: Exercise, after loggedWeight: Double?, step: Double) -> Double {
        func lastTimeWeight(_ number: Int) -> Double? {
            set(number, of: exercise).map { ($0.weight / step).rounded() * step }
        }

        guard let loggedWeight else { return lastTimeWeight(number) ?? 0 }
        guard lastTimeWeight(number - 1) == loggedWeight else { return loggedWeight }
        return lastTimeWeight(number) ?? loggedWeight
    }
}
