//
//  ProgressInsight.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - ProgressInsight
/// The insight card's line about the fastest-improving lift: "Barbell Squat is up 9 kg in
/// 8 weeks." Tapping it opens that exercise's detail.
///
/// The gain is in whole kilograms, the difference between the est. 1RMs as the app shows them
/// everywhere else (`oneRepMaxFormatted`), so "up 9 kg" matches a best that went from 119 kg to
/// 128 kg. A gain that rounds to nothing reads "less than 1 kg".
struct ProgressInsight: Equatable {

    // MARK: - Properties
    let definition: ExerciseDefinition
    /// e.g. "Barbell Squat is up 9 kg in 8 weeks."
    let title: String
    let subtitle: String
    /// e.g. "Barbell Squat's estimated one-rep max is up 9 kg in 8 weeks. Your fastest-improving lift."
    let accessibilityLabel: String

    // MARK: - Initializers
    init(improvement: LiftImprovement, range: StatsRange) {
        let name = improvement.definition.name
        let gain = Int(improvement.bestEstimatedOneRepMax.rounded() - improvement.baselineEstimatedOneRepMax.rounded())
        let amount = gain >= 1 ? "\(gain.formatted()) kg" : "less than 1 kg"

        definition = improvement.definition
        title = "\(name) is up \(amount) in \(range.periodPhrase)."
        subtitle = "Your fastest-improving lift"
        accessibilityLabel = "\(name)'s estimated one-rep max is up \(amount) in \(range.periodPhrase). \(subtitle)."
    }
}
