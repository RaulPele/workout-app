//
//  Workout+Copy.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Foundation

extension Workout {

    /// A copy with fresh identifiers and a unique name, e.g. "Push Day Copy" or "Push Day Copy 2".
    func duplicate(existingNames: [String]) -> Workout {
        let copiedExercises = exercises.map { exercise in
            Exercise(
                id: UUID(),
                definition: exercise.definition,
                numberOfSets: exercise.numberOfSets,
                setData: ExerciseSet(id: UUID(), reps: exercise.setData.reps),
                restBetweenSets: exercise.restBetweenSets
            )
        }
        return Workout(id: UUID(), name: Self.freeName("\(name) Copy", existingNames: existingNames), exercises: copiedExercises)
    }

    /// The name, or with the first free number when it's taken: "Full Body 2".
    static func freeName(_ name: String, existingNames: [String]) -> String {
        let isTaken = { (candidate: String) in
            existingNames.contains {
                $0.compare(candidate, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }
        }
        var candidate = name
        var counter = 2
        while isTaken(candidate) {
            candidate = "\(name) \(counter)"
            counter += 1
        }
        return candidate
    }
}
