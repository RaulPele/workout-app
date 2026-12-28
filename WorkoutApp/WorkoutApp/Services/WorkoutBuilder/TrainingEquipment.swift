//
//  TrainingEquipment.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - TrainingEquipment
/// What an exercise needs, as marked in `ExerciseMarks.json`. The catalog's own `Equipment` can't answer
/// that: it says "barbell" for a bench press, and nothing about the bench or the rack.
enum TrainingEquipment: String, Codable, CaseIterable, Hashable {
    case barbell
    case ezCurlBar = "e-z curl bar"
    case dumbbells
    case bench
    case rack
    case pullUpBar = "pull-up bar"
    case kettlebells
    case bands
    case cables
    case machines
    case medicineBall = "medicine ball"
    case exerciseBall = "exercise ball"

    // Not offered as a choice, so only a full gym has them.
    case inclineBench = "incline bench"
    case declineBench = "decline bench"
    case preacherBench = "preacher bench"
    case backExtensionBench = "back extension bench"
    case dipBars = "dip bars"
    case captainsChair = "captain's chair"
    case trapBar = "trap bar"
    case landmine
    case dipBelt = "dip belt"
    case abWheel = "ab wheel"
    case wristRoller = "wrist roller"
    case box
    case footAnchor = "foot anchor"

    // MARK: - Properties
    /// The ones to pick from under "Some equipment", in the order they're shown.
    static let choices: [TrainingEquipment] = [
        .barbell, .ezCurlBar, .dumbbells, .bench, .rack, .pullUpBar, .kettlebells, .bands, .cables,
        .machines, .medicineBall, .exerciseBall
    ]

    var displayName: String {
        switch self {
        case .ezCurlBar: "E-Z Curl Bar"
        case .rack: "Squat Rack"
        case .pullUpBar: "Pull-Up Bar"
        default: rawValue.capitalized
        }
    }
}

// MARK: - Ready-made Sets
extension Set<TrainingEquipment> {
    static let fullGym = Set(TrainingEquipment.allCases)
    static let noEquipment: Set<TrainingEquipment> = []
}
