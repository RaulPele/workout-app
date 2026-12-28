//
//  WorkoutFocus.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutFocus
/// What to train.
enum WorkoutFocus: Hashable {
    case fullBody
    case upperBody
    case lowerBody
    case push
    case pull
    case core
    /// One or more muscles, in the order they were picked.
    case muscles([MuscleGroup])

    // MARK: - Properties
    static let readyMade: [WorkoutFocus] = [.fullBody, .upperBody, .lowerBody, .push, .pull, .core]

    /// The choice's title, and the suggested workout's name.
    var title: String {
        switch self {
        case .fullBody: "Full Body"
        case .upperBody: "Upper Body"
        case .lowerBody: "Lower Body"
        case .push: "Push"
        case .pull: "Pull"
        case .core: "Core"
        case .muscles(let muscles) where muscles.count <= 3: muscles.map(\.displayName).joined(separator: ", ")
        case .muscles: "Custom Workout"
        }
    }

    /// The places to fill, most important first, so a short workout gets the first few. A long one goes
    /// through them again.
    var slots: [WorkoutSlot] {
        switch self {
        case .fullBody:
            [
                WorkoutSlot(.quadriceps), WorkoutSlot(.chest), WorkoutSlot(.lats, .middleBack),
                WorkoutSlot(.hamstrings, .glutes, .lowerBack), WorkoutSlot(.shoulders), WorkoutSlot(.abdominals),
                WorkoutSlot(.lats, .middleBack), WorkoutSlot(.biceps), WorkoutSlot(.triceps), WorkoutSlot(.calves)
            ]
        case .upperBody:
            [
                WorkoutSlot(.chest), WorkoutSlot(.lats, .middleBack), WorkoutSlot(.shoulders),
                WorkoutSlot(.lats, .middleBack), WorkoutSlot(.biceps), WorkoutSlot(.triceps), WorkoutSlot(.chest),
                WorkoutSlot(.shoulders), WorkoutSlot(.traps)
            ]
        case .lowerBody:
            [
                WorkoutSlot(.quadriceps), WorkoutSlot(.hamstrings, .lowerBack, force: .pull), WorkoutSlot(.quadriceps),
                WorkoutSlot(.glutes), WorkoutSlot(.calves), WorkoutSlot(.hamstrings), WorkoutSlot(.quadriceps),
                WorkoutSlot(.abductors, .adductors), WorkoutSlot(.lowerBack)
            ]
        case .push:
            [
                WorkoutSlot(.chest), WorkoutSlot(.shoulders, force: .push), WorkoutSlot(.triceps),
                WorkoutSlot(.chest), WorkoutSlot(.shoulders, force: .push), WorkoutSlot(.triceps)
            ]
        case .pull:
            [
                WorkoutSlot(.lats), WorkoutSlot(.middleBack), WorkoutSlot(.biceps),
                WorkoutSlot(.shoulders, force: .pull), WorkoutSlot(.biceps), WorkoutSlot(.traps),
                WorkoutSlot(.lats, .middleBack), WorkoutSlot(.lowerBack, force: .pull), WorkoutSlot(.forearms)
            ]
        case .core:
            [WorkoutSlot(.abdominals)]
        case .muscles(let muscles):
            Self.importance.filter(muscles.contains).map { WorkoutSlot($0) }
        }
    }

    // MARK: - Private Properties
    /// Big muscles first, with legs and upper body taking turns, so many muscles in little time stays balanced.
    private static let importance: [MuscleGroup] = [
        .quadriceps, .chest, .lats, .hamstrings, .shoulders, .middleBack, .glutes, .triceps, .biceps, .abdominals,
        .lowerBack, .calves, .traps, .forearms, .abductors, .adductors, .neck
    ]
}
