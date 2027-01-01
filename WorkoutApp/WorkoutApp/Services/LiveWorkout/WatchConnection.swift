//
//  WatchConnection.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - WatchConnection
/// How a workout that runs on the Watch gets to this iPhone.
enum WatchConnection: Equatable {
    case connected
    /// The workout carries on there. What's known about it here is from `lastUpdate`.
    case lost(lastUpdate: Date)
}
