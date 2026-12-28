//
//  PlannedExercise.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - PlannedExercise
/// An exercise in a workout that's still being put together.
struct PlannedExercise: Hashable {

    // MARK: - Role
    /// In the order they're done.
    enum Role: CaseIterable {
        case explosive
        /// A lift for several muscles that can be heavy, such as a squat or a row.
        case mainLift
        case compound
        case small
        case core
    }

    // MARK: - Constants
    private static let explosiveMovements: Set<String> = ["power clean", "box jump"]
    private static let mainLiftReps = 6
    static let strengthReps = 5

    // MARK: - Properties
    let exercise: MarkedExercise
    let role: Role
    let goal: WorkoutGoal
    let restSeconds: Int
    var sets: Int

    // MARK: - Computed Properties
    /// Heavier for the main lifts, lighter for the small ones, within both the goal and what suits the exercise.
    var reps: Int {
        let suitable = goal.reps.clamped(to: exercise.reps)
        let wanted = switch (goal, role) {
        case (.muscle, .explosive), (.muscle, .mainLift): 8
        case (.muscle, .compound): 10
        case (.muscle, .small), (.muscle, .core): 12
        case (.strength, _): Self.strengthReps
        case (.endurance, .small), (.endurance, .core): 20
        case (.endurance, _): 15
        }
        return min(max(wanted, suitable.lowerBound), suitable.upperBound)
    }

    var seconds: Int {
        WorkoutDuration.seconds(sets: sets, reps: reps, restSeconds: restSeconds, eachSide: exercise.marks.eachSide)
    }

    var workoutExercise: Exercise {
        Exercise(
            id: UUID(),
            definition: exercise.definition,
            numberOfSets: sets,
            setData: ExerciseSet(id: UUID(), reps: reps),
            restBetweenSets: TimeInterval(restSeconds)
        )
    }

    // MARK: - Methods
    static func role(of exercise: MarkedExercise) -> Role {
        if exercise.definition.primaryMuscles.contains(.abdominals) { return .core }
        if explosiveMovements.contains(exercise.movement) { return .explosive }
        // The catalog calls a Superman compound, but it's no lift.
        guard exercise.definition.mechanic == .compound, exercise.definition.force != .static else { return .small }
        return exercise.reps.lowerBound <= mainLiftReps ? .mainLift : .compound
    }
}
