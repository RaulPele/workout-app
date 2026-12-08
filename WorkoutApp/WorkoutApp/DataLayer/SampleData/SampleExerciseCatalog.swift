//
//  SampleExerciseCatalog.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - SampleExerciseCatalog
/// The exercises the sample workouts use: entries from free-exercise-db (the catalog the backend
/// serves), with its ids, names, muscles and equipment, and how heavy they are in the sample data.
enum SampleExerciseCatalog {

    // MARK: - Push
    static let benchPress = definition(
        id: "Barbell_Bench_Press_-_Medium_Grip", name: "Barbell Bench Press - Medium Grip",
        force: .push, mechanic: .compound, equipment: .barbell,
        primary: [.chest], secondary: [.shoulders, .triceps]
    )
    static let militaryPress = definition(
        id: "Standing_Military_Press", name: "Standing Military Press",
        force: .push, mechanic: .compound, equipment: .barbell,
        primary: [.shoulders], secondary: [.triceps]
    )
    static let inclineDumbbellPress = definition(
        id: "Incline_Dumbbell_Press", name: "Incline Dumbbell Press",
        force: .push, mechanic: .compound, equipment: .dumbbell,
        primary: [.chest], secondary: [.shoulders, .triceps]
    )
    static let sideLateralRaise = definition(
        id: "Side_Lateral_Raise", name: "Side Lateral Raise",
        force: .push, mechanic: .isolation, equipment: .dumbbell,
        primary: [.shoulders], secondary: []
    )
    static let tricepsPushdown = definition(
        id: "Triceps_Pushdown", name: "Triceps Pushdown",
        force: .push, mechanic: .isolation, equipment: .cable,
        primary: [.triceps], secondary: []
    )

    // MARK: - Pull
    /// The bodyweight exercise: weight 0, so no est. 1RM and no PRs.
    static let pullups = definition(
        id: "Pullups", name: "Pullups",
        force: .pull, mechanic: .compound, equipment: .bodyOnly,
        primary: [.lats], secondary: [.biceps, .middleBack]
    )
    static let bentOverRow = definition(
        id: "Bent_Over_Barbell_Row", name: "Bent Over Barbell Row",
        force: .pull, mechanic: .compound, equipment: .barbell,
        primary: [.middleBack], secondary: [.biceps, .lats, .shoulders]
    )
    static let latPulldown = definition(
        id: "Wide-Grip_Lat_Pulldown", name: "Wide-Grip Lat Pulldown",
        force: .pull, mechanic: .compound, equipment: .cable,
        primary: [.lats], secondary: [.biceps, .middleBack, .shoulders]
    )
    /// Sets of 15: too many reps for an est. 1RM.
    static let facePull = definition(
        id: "Face_Pull", name: "Face Pull",
        force: .pull, level: .intermediate, mechanic: .compound, equipment: .cable,
        primary: [.shoulders], secondary: [.middleBack]
    )
    static let barbellCurl = definition(
        id: "Barbell_Curl", name: "Barbell Curl",
        force: .pull, mechanic: .isolation, equipment: .barbell,
        primary: [.biceps], secondary: [.forearms]
    )

    // MARK: - Legs
    static let squat = definition(
        id: "Barbell_Squat", name: "Barbell Squat",
        force: .push, mechanic: .compound, equipment: .barbell,
        primary: [.quadriceps], secondary: [.calves, .glutes, .hamstrings, .lowerBack]
    )
    static let romanianDeadlift = definition(
        id: "Romanian_Deadlift", name: "Romanian Deadlift",
        force: .pull, level: .intermediate, mechanic: .compound, equipment: .barbell,
        primary: [.hamstrings], secondary: [.calves, .glutes, .lowerBack]
    )
    static let legPress = definition(
        id: "Leg_Press", name: "Leg Press",
        force: .push, mechanic: .compound, equipment: .machine,
        primary: [.quadriceps], secondary: [.calves, .glutes, .hamstrings]
    )
    static let lyingLegCurl = definition(
        id: "Lying_Leg_Curls", name: "Lying Leg Curls",
        force: .pull, mechanic: .isolation, equipment: .machine,
        primary: [.hamstrings], secondary: []
    )
    static let calfRaise = definition(
        id: "Standing_Calf_Raises", name: "Standing Calf Raises",
        force: .push, mechanic: .isolation, equipment: .machine,
        primary: [.calves], secondary: []
    )
    static let cableCrunch = definition(
        id: "Cable_Crunch", name: "Cable Crunch",
        force: .pull, mechanic: .isolation, equipment: .cable,
        primary: [.abdominals], secondary: []
    )

    // MARK: - Loads
    /// Today's working weight, how fast it grew, and the plate or dumbbell step, by definition id.
    static let loads: [String: SampleLoad] = [
        benchPress.id: SampleLoad(todayWeight: 82.5, weeklyGain: 0.006, increment: 2.5),
        militaryPress.id: SampleLoad(todayWeight: 50, weeklyGain: 0.005, increment: 2.5),
        inclineDumbbellPress.id: SampleLoad(todayWeight: 30, weeklyGain: 0.005, increment: 2),
        sideLateralRaise.id: SampleLoad(todayWeight: 10, weeklyGain: 0.004, increment: 2),
        tricepsPushdown.id: SampleLoad(todayWeight: 35, weeklyGain: 0.005, increment: 2.5),
        pullups.id: .bodyweight,
        bentOverRow.id: SampleLoad(todayWeight: 72.5, weeklyGain: 0.006, increment: 2.5),
        latPulldown.id: SampleLoad(todayWeight: 62.5, weeklyGain: 0.005, increment: 2.5),
        facePull.id: SampleLoad(todayWeight: 25, weeklyGain: 0.004, increment: 2.5),
        barbellCurl.id: SampleLoad(todayWeight: 35, weeklyGain: 0.005, increment: 2.5),
        squat.id: SampleLoad(todayWeight: 110, weeklyGain: 0.008, increment: 2.5),
        romanianDeadlift.id: SampleLoad(todayWeight: 100, weeklyGain: 0.006, increment: 2.5),
        legPress.id: SampleLoad(todayWeight: 180, weeklyGain: 0.002, increment: 5),
        lyingLegCurl.id: SampleLoad(todayWeight: 45, weeklyGain: 0.004, increment: 2.5),
        calfRaise.id: SampleLoad(todayWeight: 80, weeklyGain: 0.003, increment: 2.5),
        cableCrunch.id: SampleLoad(todayWeight: 40, weeklyGain: 0.004, increment: 2.5)
    ]

    // MARK: - Private Methods
    private static func definition(
        id: String,
        name: String,
        force: ExerciseForce,
        level: ExerciseLevel = .beginner,
        mechanic: ExerciseMechanic,
        equipment: Equipment,
        primary: [MuscleGroup],
        secondary: [MuscleGroup]
    ) -> ExerciseDefinition {
        ExerciseDefinition(
            id: id,
            name: name,
            force: force,
            level: level,
            mechanic: mechanic,
            equipment: equipment,
            primaryMuscles: primary,
            secondaryMuscles: secondary,
            instructions: [],
            category: .strength,
            images: ["\(id)/0.jpg", "\(id)/1.jpg"]
        )
    }
}
