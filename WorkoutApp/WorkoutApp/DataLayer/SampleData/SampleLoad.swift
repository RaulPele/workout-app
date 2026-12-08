//
//  SampleLoad.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - SampleLoad
/// How heavy an exercise is in the sample data: today's working weight, and how fast it grew to
/// get there, so older sessions are lighter.
struct SampleLoad: Sendable {

    // MARK: - Properties
    /// Kilograms per set today; 0 for a bodyweight exercise.
    let todayWeight: Double
    /// Fraction of today's weight gained per week, e.g. 0.006 is about 5% in 8 weeks.
    let weeklyGain: Double
    /// The smallest step: 2.5 kg plates, 2 kg dumbbells.
    let increment: Double

    static let bodyweight = SampleLoad(todayWeight: 0, weeklyGain: 0, increment: 1)

    var isBodyweight: Bool {
        todayWeight == 0
    }

    // MARK: - Weight
    /// The working weight `weeksAgo` weeks before today, rounded down to the increment and never
    /// below 55% of today's.
    func weight(weeksAgo: Double) -> Double {
        guard !isBodyweight else { return 0 }
        let weight = todayWeight * max(0.55, 1 - weeklyGain * max(0, weeksAgo))
        return rounded(weight)
    }

    /// `weight` rounded down to the increment, at least one increment.
    func rounded(_ weight: Double) -> Double {
        max(increment, (weight / increment + 1e-9).rounded(.down) * increment)
    }

    // MARK: - Lookup
    /// The catalog's load for a sample exercise, or a guess from the equipment (and a few names)
    /// for the user's own exercises.
    static func load(for definition: ExerciseDefinition) -> SampleLoad {
        if let load = SampleExerciseCatalog.loads[definition.id] {
            return load
        }

        let bodyweightNames = ["pull-up", "pullup", "chin-up", "chinup", "push-up", "pushup", "dip", "plank", "crunch", "sit-up", "leg raise"]
        let name = definition.name.lowercased()
        if bodyweightNames.contains(where: name.contains) && definition.equipment != .cable && definition.equipment != .machine {
            return .bodyweight
        }

        switch definition.equipment {
        case .barbell: return SampleLoad(todayWeight: 60, weeklyGain: 0.005, increment: 2.5)
        case .dumbbell: return SampleLoad(todayWeight: 20, weeklyGain: 0.005, increment: 2)
        case .cable: return SampleLoad(todayWeight: 35, weeklyGain: 0.005, increment: 2.5)
        case .machine: return SampleLoad(todayWeight: 60, weeklyGain: 0.004, increment: 5)
        case .kettlebells: return SampleLoad(todayWeight: 16, weeklyGain: 0.004, increment: 4)
        case .ezCurlBar: return SampleLoad(todayWeight: 30, weeklyGain: 0.005, increment: 2.5)
        case .medicineBall: return SampleLoad(todayWeight: 6, weeklyGain: 0.003, increment: 1)
        case .bands, .bodyOnly, .exerciseBall, .foamRoll: return .bodyweight
        case .other, nil: return SampleLoad(todayWeight: 30, weeklyGain: 0.005, increment: 2.5)
        }
    }
}
