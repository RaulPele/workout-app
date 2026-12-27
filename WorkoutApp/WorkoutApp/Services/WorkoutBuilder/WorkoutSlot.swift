//
//  WorkoutSlot.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - WorkoutSlot
/// One place in a workout, filled by one exercise for any of `muscles`.
struct WorkoutSlot: Hashable {

    // MARK: - Properties
    let muscles: [MuscleGroup]
    /// Tells the front of the shoulders (push) from the back (pull): the catalog has one muscle for both.
    let force: ExerciseForce?

    // MARK: - Initializers
    init(_ muscles: [MuscleGroup], force: ExerciseForce? = nil) {
        self.muscles = muscles
        self.force = force
    }

    init(_ muscles: MuscleGroup..., force: ExerciseForce? = nil) {
        self.init(muscles, force: force)
    }

    // MARK: - Methods
    func isMain(for definition: ExerciseDefinition) -> Bool {
        matchesForce(of: definition) && definition.primaryMuscles.contains(where: muscles.contains)
    }

    /// Whether the exercise uses one of the muscles on the side. Only within the same half of the body: a
    /// chin-up works for biceps, a goblet squat doesn't for shoulders.
    func isSecondary(for definition: ExerciseDefinition) -> Bool {
        matchesForce(of: definition) && definition.secondaryMuscles.contains { muscle in
            muscles.contains(muscle) && definition.primaryMuscles.contains { Self.half(of: $0) == Self.half(of: muscle) }
        }
    }

    // MARK: - Private Methods
    private enum Half {
        case upper, lower, middle
    }

    private static func half(of muscle: MuscleGroup) -> Half {
        switch muscle {
        case .chest, .lats, .middleBack, .shoulders, .traps, .biceps, .triceps, .forearms, .neck: .upper
        case .quadriceps, .hamstrings, .glutes, .calves, .abductors, .adductors, .lowerBack: .lower
        case .abdominals: .middle
        }
    }

    private func matchesForce(of definition: ExerciseDefinition) -> Bool {
        force == nil || definition.force == force
    }
}
