//
//  WorkoutExerciseItem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - WorkoutExerciseItem
/// A row of the running workout's exercise list.
struct WorkoutExerciseItem: Identifiable, Equatable {

    // MARK: - State
    enum State {
        case done
        case current
        case later
    }

    // MARK: - Properties
    /// Its place in the workout, counting from 1. Two rows can be the same exercise.
    let position: Int
    let exercise: Exercise
    let state: State
    /// "4 sets · 80 kg × 6 best", "3 × 8 · No sets yet", "3 × 10 · Last 26 × 10". Without a plan, "2 sets logged".
    let detail: String

    var id: Int { position }

    var accessibilityLabel: String {
        let status = switch state {
        case .done: "done"
        case .current: "now"
        case .later: "later"
        }
        return "Exercise \(position), \(exercise.name), \(status), \(detail)"
    }

    // MARK: - Public Methods
    static func items(progress: WorkoutProgress, stats: WorkoutStats?) -> [WorkoutExerciseItem] {
        progress.isFreestyle ? freestyleItems(progress: progress) : plannedItems(progress: progress, stats: stats)
    }

    // MARK: - Private Methods
    /// In the order they were added, which stays the same when the workout goes back to one.
    private static func freestyleItems(progress: WorkoutProgress) -> [WorkoutExerciseItem] {
        progress.exerciseQueue.enumerated().map { index, exercise in
            let sets = progress.loggedSets(of: exercise)
            let state: State = if index == progress.currentExerciseIndex {
                .current
            } else {
                sets.isEmpty ? .later : .done
            }
            let detail = if sets.isEmpty {
                "No sets yet"
            } else {
                state == .current ? "\(setsText(sets.count)) logged" : freestyleDoneDetail(sets)
            }
            return WorkoutExerciseItem(position: index + 1, exercise: exercise, state: state, detail: detail)
        }
    }

    /// "4 sets · 8, 8, 7, 6 reps" for body weight, where the best set says little.
    private static func freestyleDoneDetail(_ sets: [PerformedSet]) -> String {
        guard sets.allSatisfy({ $0.weight == 0 }) else { return doneDetail(sets) }
        let reps = sets.map { "\($0.reps)" }.joined(separator: ", ")
        return "\(setsText(sets.count)) · \(reps) \(reps == "1" ? "rep" : "reps")"
    }

    private static func plannedItems(progress: WorkoutProgress, stats: WorkoutStats?) -> [WorkoutExerciseItem] {
        var items = progress.completedExercises.enumerated().map { index, performed in
            WorkoutExerciseItem(
                position: index + 1,
                exercise: performed.exercise,
                state: .done,
                detail: doneDetail(performed.sets)
            )
        }
        if !progress.isComplete, let current = progress.currentExercise {
            let count = progress.currentSets.count
            items.append(WorkoutExerciseItem(
                position: items.count + 1,
                exercise: current,
                state: .current,
                detail: "\(current.targetSummary) · \(count == 0 ? "No sets yet" : "\(setsText(count)) logged")"
            ))
        }
        for exercise in progress.remainingExercises {
            let lastSet = ExerciseLastSet(history: stats?.history(for: exercise.definition))
            items.append(WorkoutExerciseItem(
                position: items.count + 1,
                exercise: exercise,
                state: .later,
                detail: [exercise.targetSummary, lastSet?.text].compactMap(\.self).joined(separator: " · ")
            ))
        }
        return items
    }

    private static func doneDetail(_ sets: [PerformedSet]) -> String {
        let best = sets.reduce(nil as PerformedSet?) { best, set in
            guard let best else { return set }
            return set.isBetterSet(than: best) ? set : best
        }
        guard let best else { return setsText(sets.count) }
        return "\(setsText(sets.count)) · \(LastTimeSet(reps: best.reps, weight: best.weight).text) best"
    }

    private static func setsText(_ count: Int) -> String {
        "\(count) \(count == 1 ? "set" : "sets")"
    }
}
