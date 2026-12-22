//
//  DragonGrowth.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - DragonGrowth
/// How far the dragon has grown: each stage with where it stands, and the way to the next one.
struct DragonGrowth: Equatable {

    // MARK: - Step
    struct Step: Identifiable, Equatable {
        enum Status {
            case past
            case current
            case locked
        }

        let stage: DragonStage
        let status: Status
        /// "Hatched", "Now", "At 100".
        let caption: String

        var id: DragonStage { stage }
    }

    // MARK: - Properties
    let steps: [Step]
    /// 0–1, from no workouts to what the next stage takes.
    let progress: Double
    /// "86 of 100 workouts. 14 more and he grows up."
    let progressText: String

    // MARK: - Initializers
    init(workoutCount: Int) {
        // The last stage has no art yet: reaching it doesn't make him it.
        let current = DragonStage(workoutCount: workoutCount).drawn
        let stages = DragonStage.allCases
        let currentIndex = stages.firstIndex(of: current) ?? 0

        steps = stages.enumerated().map { index, stage in
            if index < currentIndex {
                Step(stage: stage, status: .past, caption: stage == .egg ? "Hatched" : "Grew up")
            } else if index == currentIndex {
                Step(stage: stage, status: .current, caption: "Now")
            } else {
                Step(
                    stage: stage,
                    status: .locked,
                    caption: workoutCount < stage.requiredWorkouts ? "At \(stage.requiredWorkouts)" : "On its way"
                )
            }
        }

        let next = stages.dropFirst(currentIndex + 1).first ?? current
        let required = next.requiredWorkouts
        progress = required > 0 ? min(1, Double(workoutCount) / Double(required)) : 1

        let missing = required - workoutCount
        progressText = switch next {
        case .egg, .hatchling:
            "Finish a workout with at least one logged set and he hatches."
        case .young:
            "\(workoutCount) of \(required) workouts. \(missing) more and he grows up."
        case .champion where missing > 0:
            "\(workoutCount) of \(required) workouts. \(missing) more and he's a champion."
        case .champion:
            "\(workoutCount.formatted()) workouts. His champion look is on its way."
        }
    }
}
