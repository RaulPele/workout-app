//
//  WorkoutChoiceTexts.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - WorkoutGoal
extension WorkoutGoal {
    /// "3 to 4 sets of 8 to 12 reps, 1:30 rest".
    var caption: String {
        // In a strength workout, only what can be loaded for so few reps gets these numbers.
        let exercises = self == .strength ? " on the big lifts" : ""
        return "\(sets.lowerBound) to \(sets.upperBound) sets of \(reps.lowerBound) to \(reps.upperBound) reps\(exercises), "
            + "\(TimeInterval(restSeconds).restFormatted) rest"
    }
}

// MARK: - AvailableEquipment.Kind
extension AvailableEquipment.Kind {
    var title: String {
        switch self {
        case .fullGym: "Full gym"
        case .some: "Some equipment"
        case .none: "No equipment"
        }
    }

    var caption: String {
        switch self {
        case .fullGym: "Barbells, dumbbells, cables and machines"
        case .some: "Pick what you have, at home or in your gym"
        case .none: "Body weight only"
        }
    }
}

// MARK: - TrainingEquipment
extension TrainingEquipment {
    /// For a sentence: "a barbell", "dumbbells".
    var nameInSentence: String {
        let name = displayName.lowercased()
        return switch self {
        case .dumbbells, .kettlebells, .bands, .cables, .machines, .dipBars: name
        case .ezCurlBar, .inclineBench, .exerciseBall, .abWheel: "an \(name)"
        default: "a \(name)"
        }
    }

    /// How likely someone is to have it or get it, for suggesting only a few.
    static let easiestToGetFirst: [TrainingEquipment] = [
        .dumbbells, .bands, .barbell, .kettlebells, .pullUpBar, .bench, .machines, .cables, .rack, .ezCurlBar,
        .exerciseBall, .medicineBall
    ]
}
