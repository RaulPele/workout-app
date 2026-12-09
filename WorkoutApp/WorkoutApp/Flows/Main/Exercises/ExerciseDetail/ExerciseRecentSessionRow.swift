//
//  ExerciseRecentSessionRow.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - ExerciseRecentSessionRow
/// One row of "Recent sessions" on Exercise detail, ready to show: "6 Dec · 82.5 kg × 5 PR · 96 kg".
struct ExerciseRecentSessionRow: Identifiable, Equatable {
    /// The session's id.
    let id: UUID
    /// e.g. "6 Dec", with the year when it isn't this year.
    let dateText: String
    /// The session's best set, e.g. "82.5 kg × 5" or "12 reps".
    let topSetText: String
    /// Whether the session set a PR. The top set is always the PR set when there is one.
    let isPR: Bool
    /// The last column: the session's est. 1RM ("96 kg"), or its total reps for bodyweight.
    let valueText: String
    /// The whole row for VoiceOver.
    let accessibilityLabel: String
}
