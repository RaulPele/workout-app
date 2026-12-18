//
//  RecentlyTrainedExercise.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import Foundation

// MARK: - RecentlyTrainedExercise
/// A row of the library's "Recently trained": an exercise done lately, its best number and a
/// line through its latest sessions. The number is the one Exercise detail's first tile shows:
/// the best est. 1RM, or best reps for a bodyweight exercise.
struct RecentlyTrainedExercise: Identifiable, Equatable {

    // MARK: - Properties
    /// How many sessions the line goes back.
    static let trendLength = 8

    /// Keyed the stats engine's way: by id, or by name for exercises with nothing but a name.
    let id: ExerciseKey
    /// What the row shows and opens: the library's own exercise when it has this one, so the
    /// detail offers Edit; otherwise the exercise as the latest session saved it.
    let definition: ExerciseDefinition
    /// Whether `definition` is in the library, so the row can offer Edit and Delete.
    let isInLibrary: Bool
    /// "96 kg", "12".
    let valueText: String
    /// "Est. 1RM", "Best reps".
    let valueLabel: String
    /// "estimated one-rep max 96 kg", "best 12 reps".
    let spokenValue: String
    /// The latest sessions' est. 1RM (best reps for bodyweight), oldest first.
    let trend: [Double]

    // MARK: - Initializers
    /// `libraryDefinition` is the library's exercise with the same `ExerciseKey`, if any.
    init(history: ExerciseHistory, libraryDefinition: ExerciseDefinition?) {
        id = history.key
        definition = libraryDefinition ?? history.definition
        isInLibrary = libraryDefinition != nil

        if history.isBodyweight, let bestSet = history.bestSet {
            valueText = bestSet.reps.formatted()
            valueLabel = "Best reps"
            spokenValue = "best \(bestSet.reps) \(bestSet.reps == 1 ? "rep" : "reps")"
            trend = history.records.compactMap { $0.bestSet.map { Double($0.reps) } }.suffix(Self.trendLength)
        } else if let oneRepMax = history.bestEstimatedOneRepMax {
            valueText = oneRepMax.oneRepMaxFormatted
            valueLabel = "Est. 1RM"
            spokenValue = "estimated one-rep max \(valueText)"
            trend = history.records.compactMap(\.estimatedOneRepMax).suffix(Self.trendLength)
        } else {
            // Weighted, but never 12 reps or fewer, so there's no estimate.
            valueText = history.bestSet?.weightAndRepsText ?? "–"
            valueLabel = "Best set"
            spokenValue = "best set \(valueText)"
            trend = []
        }
    }
}
