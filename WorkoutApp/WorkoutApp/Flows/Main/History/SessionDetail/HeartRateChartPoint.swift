//
//  HeartRateChartPoint.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - HeartRateChartPoint
/// One minute of a session on the heart-rate chart: how far into the session, and the minute's
/// average heart rate.
struct HeartRateChartPoint: Identifiable, Equatable {

    // MARK: - Properties
    /// Minutes since the session started.
    let minute: Double
    /// Beats per minute.
    let bpm: Double

    var id: Double { minute }
}
