//
//  WatchAccessibilityID.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

// MARK: - WatchAccessibilityID
/// Accessibility identifiers for what the on-device tests look for. The app and `DeviceTests` both
/// compile this file, so the wording on screen can change without breaking the tests.
///
/// VoiceOver never reads identifiers; give controls a label for that.
enum WatchAccessibilityID {

    // MARK: - Workouts
    enum Workouts {
        static let rowPrefix = "workouts.row."
        /// "13-day streak". Not there without a streak, or at 40 mm.
        static let streak = "workouts.streak"
        static let loading = "workouts.loading"
        static let empty = "workouts.empty"
        static let loadError = "workouts.loadError"
        static let retry = "workouts.retry"

        /// A workout's card. Carries the name, so a test can pick a workout and tell which it got.
        static func row(named name: String) -> String {
            rowPrefix + name
        }
    }

    // MARK: - Health Access
    enum HealthAccess {
        static let message = "healthAccess.message"
    }

    // MARK: - Unfinished Workout
    enum UnfinishedWorkout {
        /// Its label has to keep the number of logged sets.
        static let message = "unfinishedWorkout.message"
        static let resume = "unfinishedWorkout.resume"
        static let discard = "unfinishedWorkout.discard"
    }

    // MARK: - Start Error
    enum StartError {
        static let message = "startError.message"
        static let retry = "startError.retry"
        static let back = "startError.back"
    }

    // MARK: - Active Set
    enum ActiveSet {
        /// "Set 2 of 4". The first two numbers in its label have to be the set and the total.
        static let setCaption = "activeSet.setCaption"
        /// "Last time, 80 kg, 6 reps". Not there when the exercise is new.
        static let lastTime = "activeSet.lastTime"
        static let log = "activeSet.log"
        static let swap = "activeSet.swap"
        static let noExercises = "activeSet.noExercises"
    }

    // MARK: - Log Set
    enum LogSet {
        /// Their values are what gets logged, such as "6 reps" and "80 kg".
        static let reps = "logSet.reps"
        static let weight = "logSet.weight"
        static let save = "logSet.save"
    }

    // MARK: - Rest
    enum Rest {
        /// The ring. Its value has to start with the time left as "1 minute, 24 seconds left".
        static let countdown = "rest.countdown"
        static let skip = "rest.skip"
    }

    // MARK: - Controls
    enum Controls {
        static let end = "controls.end"
        /// On the Pause button while the workout runs; `resume` replaces it while it's paused.
        static let pause = "controls.pause"
        static let resume = "controls.resume"
        /// What End asks when the workout is empty or very short.
        static let endQuestion = "controls.endQuestion"
        static let save = "controls.save"
        static let discard = "controls.discard"
    }

    // MARK: - Summary
    enum Summary {
        static let saving = "summary.saving"
        /// "Day 13 of your streak". The first number has to be the day.
        static let streak = "summary.streak"
        static let notSaved = "summary.notSaved"
        static let totalTime = "summary.totalTime"
        /// The first number in its label or value has to be the count.
        static let setsLogged = "summary.setsLogged"
        static let volume = "summary.volume"
        static let activeEnergy = "summary.activeEnergy"
        static let averageHeartRate = "summary.averageHeartRate"
        static let activity = "summary.activity"
        static let done = "summary.done"
    }
}
