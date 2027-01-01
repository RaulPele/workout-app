//
//  SuggestWorkoutNotice.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - SuggestWorkoutNotice
/// Says before asking that the choices leave too few exercises, or none.
struct SuggestWorkoutNotice: Hashable {

    // MARK: - Action
    enum Action: Hashable {
        case changeEquipment
        case changeAvoid

        var title: String {
            switch self {
            case .changeEquipment: "Change Equipment"
            case .changeAvoid: "Change Avoid"
            }
        }
    }

    // MARK: - Properties
    let title: String
    let message: String
    var action: Action?

    // MARK: - Initializers
    /// `nil` when a whole workout fits.
    init?(suggestion: WorkoutSuggestion, choices: WorkoutChoices) {
        switch suggestion {
        case .workout:
            return nil
        case .tooFewExercises(let suggested):
            self = Self.tooFew(suggested, choices: choices)
        case .nothing(let helpfulEquipment):
            self = Self.nothing(helpfulEquipment: helpfulEquipment, choices: choices)
        }
    }

    private init(title: String, message: String, action: Action? = nil) {
        self.title = title
        self.message = message
        self.action = action
    }

    // MARK: - Private Methods
    private static func tooFew(_ suggested: SuggestedWorkout, choices: WorkoutChoices) -> SuggestWorkoutNotice {
        let count = suggested.workout.exercises.count
        let isFullGym = choices.equipment == .fullGym
        let isFullBody = choices.focus == .fullBody
        let advice = if !isFullGym {
            isFullBody ? "Add equipment" : "Add equipment or more muscles"
        } else if !isFullBody {
            "Add more muscles"
        } else if !choices.avoiding.isEmpty {
            "Avoid less"
        } else {
            "Pick less time"
        }
        return SuggestWorkoutNotice(
            title: count == 1 ? "Only 1 exercise fits" : "Only \(count) exercises fit",
            message: "That's about \(suggested.estimatedMinutes.roundedToFive) of your \(choices.minutes) minutes. "
                + "\(advice) for a full workout."
        )
    }

    private static func nothing(helpfulEquipment: [TrainingEquipment], choices: WorkoutChoices) -> SuggestWorkoutNotice {
        let title = "No exercises fit"
        let muscles: String? = if case .muscles(let muscles) = choices.focus, muscles.count <= 3 {
            muscles.map { $0.displayName.lowercased() }.formatted(.list(type: .or))
        } else {
            nil
        }
        let subject = muscles.map { "Nothing trains \($0)" } ?? "Nothing fits"

        // Any one of these is enough.
        let helpful = TrainingEquipment.easiestToGetFirst.filter(helpfulEquipment.contains).prefix(3)
        if !helpful.isEmpty {
            let names = helpful.map(\.nameInSentence).formatted(.list(type: .or))
            return SuggestWorkoutNotice(
                title: title,
                message: "\(subject) with your equipment. Add \(names).",
                action: .changeEquipment
            )
        }
        if !choices.avoiding.isEmpty {
            return SuggestWorkoutNotice(
                title: title,
                message: "What you avoid leaves nothing \(muscles.map { "for \($0)" } ?? "to suggest").",
                action: .changeAvoid
            )
        }
        return SuggestWorkoutNotice(title: title, message: "\(subject) with your equipment.", action: .changeEquipment)
    }
}
