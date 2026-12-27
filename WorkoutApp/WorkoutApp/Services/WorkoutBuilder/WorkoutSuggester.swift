//
//  WorkoutSuggester.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutSuggester
/// Turns the user's choices into a draft workout, with rules and no AI. Only suggests well-known exercises
/// that have marks. A few milliseconds of work at most, so it can run on the main thread.
struct WorkoutSuggester {

    // MARK: - Constants
    /// A workout this much shorter than asked for has too few exercises.
    private static let shortestFullWorkout = 0.8

    // MARK: - Properties
    private let exercises: [MarkedExercise]
    private let marks: [String: ExerciseMarks]

    // MARK: - Initializers
    init(catalog: ExerciseCatalog) {
        marks = catalog.marks
        exercises = catalog.wellKnownExercises.compactMap { definition in
            catalog.marks[definition.id].flatMap { MarkedExercise(definition: definition, marks: $0) }
        }
    }

    // MARK: - Suggesting
    /// - Parameter previous: The suggestion to replace. The new one has other exercises where there are any.
    func suggestion(for choices: WorkoutChoices, replacing previous: Workout? = nil) -> WorkoutSuggestion {
        var generator = SystemRandomNumberGenerator()
        return suggestion(for: choices, replacing: previous, using: &generator)
    }

    /// The same generator state gives the same exercises.
    func suggestion(
        for choices: WorkoutChoices,
        replacing previous: Workout? = nil,
        using generator: inout some RandomNumberGenerator
    ) -> WorkoutSuggestion {
        let planner = WorkoutPlanner(choices: choices, candidates: candidates(for: choices))
        let previousIDs = Set(previous?.exercises.map(\.definition.id) ?? [])
        let planned = planner.plan(avoidingRepeatsOf: previousIDs, using: &generator)
        guard !planned.isEmpty else {
            return .nothing(helpfulEquipment: helpfulEquipment(for: choices))
        }

        let seconds = WorkoutDuration.seconds(ofWorkoutWith: planned.map(\.seconds))
        let suggested = SuggestedWorkout(
            workout: Workout(id: UUID(), name: choices.focus.title, exercises: planned.map(\.workoutExercise)),
            estimatedMinutes: WorkoutDuration.minutes(seconds),
            hasShorterRests: planner.hasShorterRests
        )
        let isFull = Double(seconds) >= Double(choices.minutes * 60) * Self.shortestFullWorkout
        return isFull ? .workout(suggested) : .tooFewExercises(suggested)
    }

    /// Exercises to do instead of `exercise`, best match first: for the same muscle, under the same choices,
    /// and not in the workout yet. They suit its reps, so sets, reps and rest can stay.
    func alternatives(
        to exercise: Exercise,
        in workoutExercises: [Exercise],
        for choices: WorkoutChoices
    ) -> [ExerciseDefinition] {
        let others = workoutExercises.filter { $0.id != exercise.id }
        let usedIDs = Set(others.map(\.definition.id)).union([exercise.definition.id])
        let usedMovements = Set(others.compactMap { marks[$0.definition.id]?.movement })
        let movement = marks[exercise.definition.id]?.movement
        // The user may have changed them to a number no exercise is marked for.
        let reps = min(max(exercise.setData.reps, WorkoutGoal.strength.reps.lowerBound), WorkoutGoal.endurance.reps.upperBound)
        let slot = WorkoutSlot(exercise.definition.primaryMuscles)

        let suitable = exercises.filter {
            $0.isAllowed(by: choices) && $0.reps.contains(reps) && !usedIDs.contains($0.definition.id)
        }
        let sameMuscle = suitable.filter { slot.isMain(for: $0.definition) }
        // Within a group they stay by name.
        let groups = [
            sameMuscle.filter { $0.movement == movement },
            // A Romanian deadlift for a deadlift: another main muscle, but the same lift.
            suitable.filter {
                $0.movement == movement && !slot.isMain(for: $0.definition) && slot.isSecondary(for: $0.definition)
            },
            sameMuscle.filter { $0.movement != movement && !usedMovements.contains($0.movement) },
            // Another one of something the workout already has.
            sameMuscle.filter { $0.movement != movement && usedMovements.contains($0.movement) }
        ]
        return groups.flatMap { $0 }.map(\.definition)
    }

    /// How long a workout takes, for one the user has changed too. Without a warm-up.
    func estimatedMinutes(of workoutExercises: [Exercise]) -> Int {
        let seconds = WorkoutDuration.seconds(ofWorkoutWith: workoutExercises.map {
            WorkoutDuration.seconds(
                sets: $0.numberOfSets,
                reps: $0.setData.reps,
                restSeconds: Int($0.restBetweenSets),
                eachSide: marks[$0.definition.id]?.eachSide ?? false
            )
        })
        return WorkoutDuration.minutes(seconds)
    }

    // MARK: - Private Methods
    private func candidates(for choices: WorkoutChoices) -> [MarkedExercise] {
        exercises.filter { $0.isAllowed(by: choices) && $0.goal(in: choices) != nil }
    }

    /// The equipment that would be enough on its own, next to what the user has.
    private func helpfulEquipment(for choices: WorkoutChoices) -> [TrainingEquipment] {
        TrainingEquipment.choices.filter { equipment in
            var choicesWithMore = choices
            choicesWithMore.equipment.insert(equipment)
            let candidates = candidates(for: choicesWithMore)
            return choices.focus.slots.contains { slot in
                candidates.contains { slot.isMain(for: $0.definition) }
            }
        }
    }
}
