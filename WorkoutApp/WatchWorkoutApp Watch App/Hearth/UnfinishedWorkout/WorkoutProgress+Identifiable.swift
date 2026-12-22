//
//  WorkoutProgress+Identifiable.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - WorkoutProgress Identifiable
/// Lets a sheet present an unfinished workout. There is only ever one, so its start tells it apart.
extension WorkoutProgress: Identifiable {
    var id: Date { startDate }
}
