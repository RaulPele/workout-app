//
//  RestTimeViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation
import Observation

// MARK: - RestTimeViewModel
/// Picking another rest time during a rest of a freestyle workout. Nothing changes until Done.
@MainActor
@Observable
final class RestTimeViewModel: Identifiable {

    // MARK: - Properties
    private(set) var seconds: Int
    let exerciseName: String

    @ObservationIgnored private let workout: any LiveWorkout
    @ObservationIgnored private let setting: FreestyleRestSetting
    @ObservationIgnored private let onClose: () -> Void

    // MARK: - Initializers
    init(workout: any LiveWorkout, setting: FreestyleRestSetting, onClose: @escaping () -> Void) {
        let exercise = workout.progress?.currentExercise
        self.workout = workout
        self.setting = setting
        self.onClose = onClose
        self.exerciseName = exercise?.name ?? ""
        self.seconds = exercise.map { Int($0.restBetweenSets) } ?? setting.seconds
    }

    // MARK: - Rest Time
    /// "1:30"
    var text: String {
        TimeInterval(seconds).restFormatted
    }

    var spokenText: String {
        TimeInterval(seconds).spokenDuration
    }

    var canDecrease: Bool {
        seconds > FreestyleRestSetting.range.lowerBound
    }

    var canIncrease: Bool {
        seconds < FreestyleRestSetting.range.upperBound
    }

    var scopeText: String {
        "For \(exerciseName) and exercises you haven’t started, and in your next freestyle workout."
    }

    // MARK: - Running Rest
    /// The rest can end while the time is being picked.
    var isResting: Bool {
        workout.progress?.isResting ?? false
    }

    var isPaused: Bool {
        workout.isPaused
    }

    var restStart: Date {
        workout.progress?.restStartDate ?? .now
    }

    /// What Done would leave of the rest. Negative when it has lasted longer already.
    func restRemaining(at date: Date) -> TimeInterval {
        TimeInterval(seconds) - (workout.progress?.restElapsed(at: date) ?? 0)
    }

    /// "This rest: 1:12 left", or that Done ends it.
    func effectText(remaining: TimeInterval) -> String {
        remaining > 0
            ? "This rest: \(remaining.restFormatted) left"
            : "This rest ends: you’ve had \((TimeInterval(seconds) - remaining).restFormatted)"
    }

    func spokenEffectText(remaining: TimeInterval) -> String {
        remaining > 0
            ? "This rest: \(remaining.spokenDuration) left"
            : "This rest ends: you’ve had \((TimeInterval(seconds) - remaining).spokenDuration)"
    }

    // MARK: - Event Handlers
    func handleDecreaseTapped() {
        seconds = max(seconds - FreestyleRestSetting.step, FreestyleRestSetting.range.lowerBound)
    }

    func handleIncreaseTapped() {
        seconds = min(seconds + FreestyleRestSetting.step, FreestyleRestSetting.range.upperBound)
    }

    func handleDoneTapped() {
        setting.seconds = seconds
        workout.setRestTime(TimeInterval(seconds))
        onClose()
    }

    func handleCloseTapped() {
        onClose()
    }
}
