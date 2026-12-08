//
//  Workout + Mocked.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.05.2023.
//

import Foundation

extension WorkoutSession {
    
    static let mocked1: WorkoutSession = .init(id: .init(),
                                        title: "Day 3 Week 4",
                                        workoutTemplate: .mockedWorkoutTemplate,
                                        performedExercises: [.mockedBBBenchPress, .mockedBBSquats],
                                        averageHeartRate: 155,
                                        duration: 5450,
                                        startDate: .now,
                                        endDate: Date(timeInterval: 3600, since: .now),
                                        totalCalories: 900,
                                        activeCalories: 780
    )
    
    static let mocked2: WorkoutSession = .init(id: .init(),
                                        title: "Morning session",
                                        workoutTemplate: .mockedWorkoutTemplate,
                                        performedExercises: [.mockedBBBenchPress, .mockedBBSquats],
                                        averageHeartRate: 155,
                                        duration: 5450,
                                        startDate: .now,
                                        endDate: Date(timeInterval: 3600, since: .now),
                                        totalCalories: 900,
                                        activeCalories: 780)
    
    static let mocked3: WorkoutSession = .init(id: .init(),
                                        title: "After work session",
                                        workoutTemplate: .mockedWorkoutTemplate,
                                        performedExercises: [.mockedBBBenchPress, .mockedBBSquats],
                                        averageHeartRate: 155,
                                        duration: 5450,
                                        startDate: .now,
                                        endDate: Date(timeInterval: 3600, since: .now),
                                        totalCalories: 900,
                                        activeCalories: 780)
    
    static let mocked4: WorkoutSession = .init(id: .init(),
                                        title: "TSW Day 3 Week 4",
                                        workoutTemplate: .mockedWorkoutTemplate,
                                        performedExercises: [.mockedBBBenchPress, .mockedBBSquats],
                                        averageHeartRate: 155,
                                        duration: 5450,
                                        startDate: .now,
                                        endDate: Date(timeInterval: 3600, since: .now),
                                        totalCalories: 900,
                                        activeCalories: 780
    )
    
    static let mockedSet = [WorkoutSession.mocked1, .mocked2, .mocked3, .mocked4]
}

// MARK: - Mocked History
extension WorkoutSession {

    /// Five weeks of varied sessions ending today, for History previews and mock builds.
    /// Includes a session the watch couldn't save health data for (no heart rate or calories),
    /// one stopped short of its planned sets, and a bodyweight-only session.
    static let mockedHistory: [WorkoutSession] = {
        let pushDay = Workout(id: .init(), name: "Push Day", exercises: [
            .mocked(.mockedBBBenchPress, sets: 4, reps: 6),
            .mocked(.legacy(name: "Overhead Press"), sets: 3, reps: 8),
            .mocked(.legacy(name: "Incline Dumbbell Press"), sets: 3, reps: 10)
        ])
        let pullDay = Workout(id: .init(), name: "Pull Day", exercises: [
            .mocked(.mockedPullUp, sets: 4, reps: 8),
            .mocked(.legacy(name: "Barbell Row"), sets: 3, reps: 8)
        ])
        let legDay = Workout(id: .init(), name: "Leg Day", exercises: [
            .mocked(.mockedBBSquats, sets: 4, reps: 5),
            .mocked(.legacy(name: "Romanian Deadlift"), sets: 3, reps: 8)
        ])
        let core = Workout(id: .init(), name: "Core Circuit", exercises: [
            .mocked(.legacy(name: "Hanging Leg Raise"), sets: 3, reps: 12)
        ])

        let loads: [String: Double] = [
            "Barbell Bench Press": 80, "Overhead Press": 45, "Incline Dumbbell Press": 26,
            "Pull-Up": 0, "Barbell Row": 70, "Barbell Squat": 110, "Romanian Deadlift": 90,
            "Hanging Leg Raise": 0
        ]

        // (days ago, hour, minute, workout, minutes, logged set ratio, has health data)
        let plan: [(Int, Int, Int, Workout, Double, Double, Bool)] = [
            (0, 7, 5, pushDay, 54, 1, true),
            (2, 18, 40, legDay, 61, 1, false),
            (3, 7, 15, pullDay, 50, 1, true),
            (5, 18, 20, core, 22, 1, true),
            (7, 18, 10, pushDay, 53, 1, true),
            (9, 7, 10, legDay, 58, 0.75, true),
            (11, 18, 2, pullDay, 49, 1, true),
            (15, 18, 30, pushDay, 55, 1, true),
            (17, 7, 0, legDay, 63, 1, true),
            (24, 18, 15, pullDay, 51, 1, true),
            (33, 18, 45, pushDay, 57, 1, true)
        ]

        let calendar = Calendar.current
        let now = Date.now
        return plan.compactMap { daysAgo, hour, minute, workout, minutes, setRatio, hasHealthData in
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: now),
                  var start = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) else {
                return nil
            }
            // Keep today's session in the past.
            if start.addingTimeInterval(minutes * 60) > now {
                start = now.addingTimeInterval(-(minutes + 10) * 60)
            }
            let performed = workout.exercises.map { exercise in
                let loggedSets = max(1, Int((Double(exercise.numberOfSets) * setRatio).rounded(.down)))
                let weight = loads[exercise.name] ?? 0
                return PerformedExercise(
                    id: .init(),
                    exercise: exercise,
                    sets: (0..<loggedSets).map { index in
                        PerformedSet(
                            id: .init(),
                            set: exercise.setData,
                            reps: exercise.setData.reps - (index == loggedSets - 1 ? 1 : 0),
                            weight: weight > 0 ? weight - Double(index % 2) * 2.5 : 0,
                            restTime: exercise.restBetweenSets + Double(index * 7)
                        )
                    }
                )
            }
            return WorkoutSession(
                id: .init(),
                title: nil,
                workoutTemplate: workout,
                performedExercises: performed,
                averageHeartRate: hasHealthData ? 118 + daysAgo % 17 : nil,
                duration: minutes * 60 + 12,
                startDate: start,
                endDate: start.addingTimeInterval(minutes * 60 + 12),
                totalCalories: hasHealthData ? Int(minutes * 7.5) : nil,
                activeCalories: hasHealthData ? Int(minutes * 6) : nil
            )
        }
    }()

    /// A session the watch couldn't save health data for: no heart rate or calories.
    static var mockedWithoutHealthData: WorkoutSession {
        mockedHistory.first { $0.averageHeartRate == nil } ?? mocked1
    }
}

// MARK: - Mocked Exercise
private extension Exercise {
    static func mocked(_ definition: ExerciseDefinition, sets: Int, reps: Int) -> Exercise {
        Exercise(
            id: .init(),
            definition: definition,
            numberOfSets: sets,
            setData: ExerciseSet(id: .init(), reps: reps),
            restBetweenSets: 120
        )
    }
}
