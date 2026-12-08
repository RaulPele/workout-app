//
//  DeveloperReadOutItem.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import Foundation

// MARK: - DeveloperReadOutItem
/// One line of the stats engine read-out, e.g. "This week so far" over "3 workouts · 2h 41m".
struct DeveloperReadOutItem: Identifiable, Equatable {
    let title: String
    let value: String

    var id: String { title }
}
#endif
