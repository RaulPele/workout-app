//
//  PhoneWorkoutScreen.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation

// MARK: - PhoneWorkoutScreen
/// What the workout's full screen shows. They all have the same `id`, so one takes the other's place without the
/// full screen closing in between.
enum PhoneWorkoutScreen: Identifiable {
    /// Waiting for the Watch to start one.
    case watchStart(WatchStartViewModel)
    /// The workout running on this iPhone or on the Watch.
    case workout(PhoneWorkoutViewModel)

    // MARK: - Properties
    var id: String { "workout" }

    var isStarting: Bool {
        if case .watchStart = self { true } else { false }
    }
}
