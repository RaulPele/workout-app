//
//  ExerciseListEquipment.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - ExerciseListEquipment
/// A choice in the exercise list's equipment menu.
enum ExerciseListEquipment: Hashable {
    case any
    case equipment(Equipment)
    /// Some of these need nothing at all: the data isn't consistent about it.
    case noneOrOther

    // MARK: - Properties
    /// The common ones first.
    static let choices: [ExerciseListEquipment] = [
        Equipment.barbell, .dumbbell, .cable, .machine, .kettlebells, .bands, .bodyOnly,
        .ezCurlBar, .medicineBall, .exerciseBall, .foamRoll
    ].map(Self.equipment) + [.noneOrOther]

    var title: String {
        switch self {
        case .any: "Any"
        case .equipment(let equipment): equipment.displayName
        case .noneOrOther: "None or Other"
        }
    }

    // MARK: - Methods
    func contains(_ item: ExerciseListItem) -> Bool {
        switch self {
        case .any: true
        case .equipment(let equipment): item.definition.equipment == equipment
        case .noneOrOther: item.definition.equipment == nil || item.definition.equipment == .other
        }
    }
}
