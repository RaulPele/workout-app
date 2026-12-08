//
//  MuscleGroupSetCount.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - MuscleGroupSetCount
/// One bar of "Sets by muscle group".
struct MuscleGroupSetCount: Identifiable, Equatable, Sendable {
    let category: MuscleGroupCategory
    let setCount: Int

    var id: MuscleGroupCategory { category }
}
