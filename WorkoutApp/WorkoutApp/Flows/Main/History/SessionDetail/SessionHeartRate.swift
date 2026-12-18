//
//  SessionHeartRate.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - SessionHeartRate
/// Session detail's heart-rate card, from reading Apple Health. Only `.chart` shows anything.
enum SessionHeartRate: Equatable {
    /// Reading. Nothing is shown, so a session with no samples never flashes an empty card.
    case loading
    case chart(SessionHeartRateChart)
    /// No samples, or the read failed: the card stays hidden.
    case unavailable
}
