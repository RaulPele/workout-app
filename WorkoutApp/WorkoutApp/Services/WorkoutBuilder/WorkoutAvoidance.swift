//
//  WorkoutAvoidance.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutAvoidance
/// Something to leave out of a suggested workout: a sore area, or a kind of exercise.
enum WorkoutAvoidance: String, Codable, CaseIterable, Hashable {
    case knees
    case lowerBack = "lower back"
    case shoulders
    case elbows
    case wrists
    case hips
    case ankles
    case neck
    case jumping
    case liftingOverhead = "lifting overhead"
    case onTheFloor = "on the floor"
    case hanging

    // MARK: - Properties
    static let soreAreas: [WorkoutAvoidance] = [
        .knees, .lowerBack, .shoulders, .elbows, .wrists, .hips, .ankles, .neck
    ]
    static let kindsOfExercise: [WorkoutAvoidance] = [.jumping, .liftingOverhead, .onTheFloor, .hanging]

    var displayName: String {
        switch self {
        case .onTheFloor: "On the Floor"
        default: rawValue.capitalized
        }
    }
}
