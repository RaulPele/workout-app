//
//  WorkoutSetID.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - WorkoutSetID
/// One set of a running workout. Whoever logs a set says which one they mean: with a workout on two screens, the
/// other one may have logged it already, and then it mustn't count again as the next set.
struct WorkoutSetID: Codable, Hashable, Sendable {

    // MARK: - Properties
    /// `WorkoutProgress.currentExerciseID`, not the exercise's own ID: a workout can list an exercise twice.
    let exerciseID: UUID
    /// Counts from 1.
    let number: Int
}
