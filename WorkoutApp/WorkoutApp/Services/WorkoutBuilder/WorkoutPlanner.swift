//
//  WorkoutPlanner.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutPlanner
/// Picks the exercises for one workout and gives them sets that fill the time.
struct WorkoutPlanner {

    // MARK: - Constants
    private static let maximumExercises = 12
    private static let maximumExercisesPerMuscle = 6
    /// How many main lifts get the goal's most sets from the start. The others get its fewest.
    private static let liftsWithMostSets = 2
    private static let longestWorkout = 1.05
    private static let shortWorkoutMinutes = 15
    private static let weights: Set<TrainingEquipment> = [
        .barbell, .ezCurlBar, .dumbbells, .trapBar, .cables, .machines, .pullUpBar,
        .backExtensionBench
    ]

    // MARK: - Properties
    let choices: WorkoutChoices
    /// The ones the choices allow.
    let candidates: [MarkedExercise]

    // MARK: - Computed Properties
    var hasShorterRests: Bool { choices.minutes <= Self.shortWorkoutMinutes }

    private var maximumSeconds: Int { Int(Double(choices.minutes * 60) * Self.longestWorkout) }

    // MARK: - Planning
    /// The workout in the order it's done, or nothing if no exercise fits.
    func plan(
        avoidingRepeatsOf previousIDs: Set<String>,
        using generator: inout some RandomNumberGenerator
    ) -> [PlannedExercise] {
        let pools = pools(for: choices.focus)
        var planned: [PlannedExercise] = []
        var isFull = false

        while !isFull {
            let countBefore = planned.count
            for pool in pools {
                guard let exercise = pick(from: pool, for: planned, avoidingRepeatsOf: previousIDs, using: &generator),
                      let next = plannedExercise(exercise, after: planned) else { continue }
                // A workout has at least one exercise, whatever it takes.
                guard planned.isEmpty || seconds(of: planned + [next]) <= maximumSeconds else {
                    isFull = true
                    break
                }
                planned.append(next)
                if planned.count == Self.maximumExercises {
                    isFull = true
                    break
                }
            }
            if planned.count == countBefore { isFull = true }
        }

        let ordered = Role.allCases.flatMap { role in planned.filter { $0.role == role } }
        return addingSets(to: ordered)
    }

    // MARK: - Private Methods
    private typealias Role = PlannedExercise.Role

    /// The exercises for each slot's muscles. The ones that use them on the side are for when there are none:
    /// for a muscle the user picked, or for a whole ready-made choice. One empty slot of those is just skipped.
    private func pools(for focus: WorkoutFocus) -> [[MarkedExercise]] {
        let slots = focus.slots
        let main = slots.map { slot in candidates.filter { slot.isMain(for: $0.definition) } }
        if case .muscles = focus {} else if main.contains(where: { !$0.isEmpty }) { return main }

        return zip(slots, main).map { slot, exercises in
            exercises.isEmpty ? candidates.filter { slot.isSecondary(for: $0.definition) } : exercises
        }
    }

    private func pick(
        from pool: [MarkedExercise],
        for planned: [PlannedExercise],
        avoidingRepeatsOf previousIDs: Set<String>,
        using generator: inout some RandomNumberGenerator
    ) -> MarkedExercise? {
        let usedMovements = Set(planned.map(\.exercise.movement))
        var countByMuscle: [MuscleGroup: Int] = [:]
        for muscle in planned.flatMap(\.exercise.definition.primaryMuscles) {
            countByMuscle[muscle, default: 0] += 1
        }
        var options = pool.filter { exercise in
            !usedMovements.contains(exercise.movement)
                && exercise.definition.primaryMuscles.allSatisfy {
                    countByMuscle[$0, default: 0] < Self.maximumExercisesPerMuscle
                }
        }

        // Something new comes before the best choice, or asking again could give the same workout.
        options = options.preferring { !previousIDs.contains($0.definition.id) }

        // A muscle starts with a main lift, or else with another compound exercise.
        let isFirstForMuscles = !pool.contains { exercise in
            exercise.definition.primaryMuscles.contains { countByMuscle[$0] != nil }
        }
        if isFirstForMuscles {
            options = options
                .preferring { [.mainLift, .compound].contains(PlannedExercise.role(of: $0)) }
                .preferring { PlannedExercise.role(of: $0) == .mainLift }
        }
        if hasShorterRests {
            // One side at a time takes the time of two exercises.
            options = options.preferring { !$0.marks.eachSide }
        }
        if choices.goal == .strength {
            options = options.preferring { $0.reps.contains(PlannedExercise.strengthReps) }
        }
        return weightedRandomElement(of: options, using: &generator)
    }

    private func weightedRandomElement(
        of options: [MarkedExercise],
        using generator: inout some RandomNumberGenerator
    ) -> MarkedExercise? {
        guard !options.isEmpty else { return nil }
        let weights = options.map(weight(of:))
        var remaining = Int.random(in: 0..<weights.reduce(0, +), using: &generator)
        for (option, weight) in zip(options, weights) {
            if remaining < weight { return option }
            remaining -= weight
        }
        return nil
    }

    /// Someone with a full gym mostly wants its weights and machines, not a band or a push-up. Easier to
    /// learn is likelier too. Everything keeps a chance.
    private func weight(of exercise: MarkedExercise) -> Int {
        let usesWeights = !exercise.marks.needs.isDisjoint(with: Self.weights)
            || (exercise.marks.needs.isEmpty && PlannedExercise.role(of: exercise) == .core)
        return (usesWeights ? 5 : 1) * (exercise.definition.level == .beginner ? 2 : 1)
    }

    private func plannedExercise(_ exercise: MarkedExercise, after planned: [PlannedExercise]) -> PlannedExercise? {
        guard let goal = exercise.goal(in: choices) else { return nil }
        let role = PlannedExercise.role(of: exercise)
        let hasMostSets = role == .mainLift && !hasShorterRests
            && planned.count(where: { $0.role == .mainLift }) < Self.liftsWithMostSets
        return PlannedExercise(
            exercise: exercise,
            role: role,
            goal: goal,
            restSeconds: hasShorterRests ? goal.shortRestSeconds : goal.restSeconds,
            sets: hasMostSets ? goal.sets.upperBound : goal.sets.lowerBound
        )
    }

    /// One more set at a time, from the first exercise on, while there's time.
    private func addingSets(to exercises: [PlannedExercise]) -> [PlannedExercise] {
        var result = exercises
        for index in result.indices {
            while result[index].sets < result[index].goal.sets.upperBound {
                var longer = result
                longer[index].sets += 1
                guard seconds(of: longer) <= maximumSeconds else { break }
                result = longer
            }
        }
        return result
    }

    private func seconds(of exercises: [PlannedExercise]) -> Int {
        WorkoutDuration.seconds(ofWorkoutWith: exercises.map(\.seconds))
    }
}

// MARK: - Array
private extension Array {

    /// The elements that match, or all of them if none do.
    func preferring(_ matches: (Element) -> Bool) -> [Element] {
        let preferred = filter(matches)
        return preferred.isEmpty ? self : preferred
    }
}
