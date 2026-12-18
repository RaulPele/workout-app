//
//  SessionSetRow.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - SessionSetRow
/// One logged set in Session detail's table: its weight, reps and est. 1RM, and whether it was a
/// PR. Rows are identified by position, because a set logged twice can share an id.
struct SessionSetRow: Identifiable, Equatable {

    // MARK: - Properties
    /// The set's position in its exercise, from 0.
    let id: Int
    /// "77.5 kg", or a dash for a bodyweight set.
    let weightText: String
    /// "6"
    let repsText: String
    /// "93 kg", or a dash for a bodyweight set or one of more than 12 reps.
    let oneRepMaxText: String
    let isPR: Bool
    /// "77.5 kg × 6", or "8 reps" for a bodyweight set: the stacked layout's line.
    let setText: String
    let accessibilityLabel: String

    /// "1" for the first set.
    var number: Int { id + 1 }

    /// Whether there's an est. 1RM to show; the stacked layout drops the line when there isn't.
    var hasOneRepMax: Bool { oneRepMaxText != Self.dash }

    private static let dash = "–"

    // MARK: - Initializers
    init(index: Int, performedSet: PerformedSet, isPR: Bool) {
        let isBodyweight = performedSet.weight <= 0
        let repsWord = performedSet.reps == 1 ? "rep" : "reps"
        let oneRepMax = performedSet.estimatedOneRepMax?.oneRepMaxFormatted

        id = index
        weightText = isBodyweight ? Self.dash : performedSet.weight.kilogramsFormatted
        repsText = performedSet.reps.formatted()
        oneRepMaxText = oneRepMax ?? Self.dash
        self.isPR = isPR
        setText = isBodyweight
            ? "\(performedSet.reps.formatted()) \(repsWord)"
            : "\(performedSet.weight.kilogramsFormatted) × \(performedSet.reps.formatted())"

        let load = isBodyweight ? "bodyweight" : performedSet.weight.kilogramsFormatted
        let record = isPR ? ", personal record" : ""
        let estimate = oneRepMax.map { ", estimated one-rep max \($0)" } ?? ""
        accessibilityLabel = "Set \(index + 1): \(load), \(performedSet.reps.formatted()) \(repsWord)\(record)\(estimate)"
    }

    // MARK: - Public Methods
    /// A row per set, in order. `record` is the stats engine's view of this exercise in this
    /// session; without it (stats not in yet, or an undated session) no set is a PR.
    static func rows(for sets: [PerformedSet], record: ExerciseSessionRecord?) -> [SessionSetRow] {
        sets.enumerated().map { index, performedSet in
            SessionSetRow(index: index, performedSet: performedSet, isPR: record?.isPR(performedSet) ?? false)
        }
    }
}
