//
//  MarkedExercise.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - MarkedExercise
/// A well-known exercise with its marks, counted in reps.
struct MarkedExercise: Hashable {

    // MARK: - Properties
    let definition: ExerciseDefinition
    let marks: ExerciseMarks
    let reps: ClosedRange<Int>

    var movement: String { marks.movement }

    // MARK: - Initializers
    /// `nil` for an exercise that isn't counted in reps, such as a plank: the app only knows reps.
    init?(definition: ExerciseDefinition, marks: ExerciseMarks) {
        guard let reps = marks.reps else { return nil }
        self.definition = definition
        self.marks = marks
        self.reps = reps
    }

    // MARK: - Methods
    /// Whether the user's equipment, sore areas and level allow it. Expert exercises never are.
    func isAllowed(by choices: WorkoutChoices) -> Bool {
        definition.level != .expert
            && marks.needs.isSubset(of: choices.equipment)
            && marks.leaveOutFor.isDisjoint(with: choices.avoiding)
    }

    /// The goal whose sets, reps and rest it gets, or `nil` if it doesn't suit the user's. In a strength
    /// workout, exercises that can't be loaded for 3 to 6 reps get the numbers for muscle: five crunches
    /// train nothing.
    func goal(in choices: WorkoutChoices) -> WorkoutGoal? {
        if reps.overlaps(choices.goal.reps) { return choices.goal }
        return choices.goal == .strength && reps.overlaps(WorkoutGoal.muscle.reps) ? .muscle : nil
    }
}
