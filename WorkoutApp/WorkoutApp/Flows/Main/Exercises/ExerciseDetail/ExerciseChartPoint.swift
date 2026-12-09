//
//  ExerciseChartPoint.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - ExerciseChartPoint
/// One session on Exercise detail's chart: its est. 1RM in kilograms, or its best reps for a
/// bodyweight exercise.
struct ExerciseChartPoint: Identifiable, Equatable {
    /// The session's id.
    let id: UUID
    let date: Date
    let value: Double
}
