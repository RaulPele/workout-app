//
//  LastTimeSet.swift
//  WorkoutApp
//
//  Created by Raul Pele on 23.12.2026.
//

import Foundation

// MARK: - LastTimeSet
/// A set from the last time an exercise was done.
struct LastTimeSet: Codable, Hashable, Sendable {

    // MARK: - Properties
    let reps: Int
    /// Kilograms. 0 for a bodyweight set.
    let weight: Double

    // MARK: - Computed Properties
    /// Such as "80 kg × 6", or "8 reps" for a bodyweight set. Never breaks across lines.
    var text: String {
        guard weight > 0 else { return "\(reps)\u{A0}\(repsUnit)" }
        return "\(weightText)\u{A0}kg\u{A0}×\u{A0}\(reps)"
    }

    /// `text` for VoiceOver, such as "80 kg, 6 reps".
    var spokenText: String {
        guard weight > 0 else { return "\(reps) \(repsUnit)" }
        return "\(weightText) kg, \(reps) \(repsUnit)"
    }

    private var weightText: String {
        weight.formatted(.number.precision(.fractionLength(0...1)))
    }

    private var repsUnit: String {
        reps == 1 ? "rep" : "reps"
    }
}
