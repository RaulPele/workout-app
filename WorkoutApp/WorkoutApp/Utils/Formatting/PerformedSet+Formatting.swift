//
//  PerformedSet+Formatting.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

extension PerformedSet {

    /// Weight and reps, e.g. "82.5 × 5", or "8 reps" for a bodyweight set.
    var weightAndRepsText: String {
        guard weight > 0 else {
            return "\(reps) \(reps == 1 ? "rep" : "reps")"
        }
        return "\(weight.formatted(.number.precision(.fractionLength(0...1)))) × \(reps)"
    }
}

extension Double {

    /// An estimated one-rep max in whole kilograms, e.g. "96 kg": a decimal would claim more
    /// precision than the estimate has.
    var oneRepMaxFormatted: String {
        "\(rounded().formatted(.number.precision(.fractionLength(0)))) kg"
    }
}
