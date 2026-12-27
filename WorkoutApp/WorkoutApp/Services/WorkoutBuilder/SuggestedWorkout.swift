//
//  SuggestedWorkout.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - SuggestedWorkout
struct SuggestedWorkout: Hashable {

    // MARK: - Properties
    /// Named after what it trains. The name may already be taken.
    let workout: Workout
    /// Without a warm-up.
    let estimatedMinutes: Int
    /// Whether rests are shorter than the goal's, to fit more in.
    let hasShorterRests: Bool
}
