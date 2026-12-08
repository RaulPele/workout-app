//
//  HeartRateSample.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - HeartRateSample
/// Heart rate over one minute of a session: a point on the heart-rate chart.
struct HeartRateSample: Identifiable, Equatable, Sendable {

    // MARK: - Properties
    /// The start of the minute.
    let date: Date
    /// Beats per minute.
    let average: Double
    let minimum: Double
    let maximum: Double

    var id: Date { date }
}

// MARK: - Array
extension Array where Element == HeartRateSample {

    /// The session's peak, e.g. "Max 162". `nil` when there are no samples.
    var maximumHeartRate: Double? {
        map(\.maximum).max()
    }
}
