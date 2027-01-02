//
//  PhoneWorkoutAccessibilityID.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

// MARK: - PhoneWorkoutAccessibilityID
/// Identifiers the device tests use to find things on the workout screens, so changing the wording can't break
/// them. `DeviceTests` compiles this file too.
enum PhoneWorkoutAccessibilityID {

    // MARK: - Starting
    static let startOnHome = "phone.home.start"
    static let startOnDetail = "phone.workoutDetail.start"
    static let startFreestyleOnHome = "phone.home.startFreestyle"
    static let startFreestyleOnWorkouts = "phone.workouts.startFreestyle"

    // MARK: - Starting on the Watch
    static let startingOnWatch = "phone.watchStart.starting"
    static let cancelWatchStart = "phone.watchStart.cancel"
    static let watchStartProblem = "phone.watchStart.problem"
    static let startOnThisIPhone = "phone.watchStart.startHere"
    static let tryWatchAgain = "phone.watchStart.tryAgain"

    // MARK: - Workout
    static let minimize = "phone.workout.minimize"
    static let pause = "phone.workout.pause"
    static let end = "phone.workout.end"
    static let elapsedTime = "phone.workout.elapsedTime"
    static let setsBar = "phone.workout.setsBar"
    static let exerciseName = "phone.workout.exerciseName"
    static let exercises = "phone.workout.exercises"
    static let bar = "phone.workout.bar"

    // MARK: - On the Watch
    static let onWatch = "phone.watch.onWatch"
    static let watchLost = "phone.watch.lost"
    /// The main button while the Watch hasn't confirmed what was asked.
    static let sending = "phone.watch.sending"
    /// The card that says that the Watch didn't do it.
    static let watchNotice = "phone.watch.notice"
    static let heartRate = "phone.watch.heartRate"
    static let activeEnergy = "phone.watch.activeEnergy"

    // MARK: - Steps
    static let setTitle = "phone.set.title"
    static let weight = "phone.set.weight"
    static let reps = "phone.set.reps"
    static let logSet = "phone.set.log"
    static let restCountdown = "phone.rest.countdown"
    static let nextSet = "phone.rest.nextSet"
    static let skipRest = "phone.rest.skip"
    static let paused = "phone.paused.title"
    static let resume = "phone.paused.resume"

    // MARK: - Freestyle
    /// An exercise in the picker that can be picked.
    static let pickerRow = "phone.freestyle.pickerRow"
    static let addExercise = "phone.freestyle.addExercise"
    static let addExerciseToList = "phone.freestyle.addExerciseToList"
    static let changeRestTime = "phone.freestyle.changeRestTime"
    static let restTime = "phone.freestyle.restTime"
    static let restTimeDone = "phone.freestyle.restTimeDone"
    static let nextExercise = "phone.freestyle.nextExercise"
    static let betweenTitle = "phone.freestyle.betweenTitle"
    static let endWorkout = "phone.freestyle.end"

    // MARK: - Ending
    static let saveWorkout = "phone.end.save"
    static let discardWorkout = "phone.end.discard"
    static let failedAction = "phone.failed.action"

    // MARK: - Unfinished workout
    static let unfinishedMessage = "phone.unfinished.message"
    static let resumeUnfinished = "phone.unfinished.resume"
    static let discardUnfinished = "phone.unfinished.discard"
}
