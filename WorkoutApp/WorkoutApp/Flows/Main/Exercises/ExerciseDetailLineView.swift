//
//  ExerciseDetailLineView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseDetailLineView
/// The second line of an exercise's row: "Yours · Chest · Barbell".
struct ExerciseDetailLineView: View {

    // MARK: - Properties
    let definition: ExerciseDefinition
    var isYours = false
    /// The muscle the row is listed under, which it doesn't repeat.
    var listedMuscle: MuscleGroup?

    // MARK: - Body
    var body: some View {
        let summary = Self.summary(of: definition, listedUnder: listedMuscle)

        Group {
            if isYours {
                Text("\(Text("Yours").foregroundStyle(.textAccent).fontWeight(.semibold)) · \(summary)")
            } else {
                Text(summary)
            }
        }
        .appFont(.caption)
        .foregroundStyle(.textSecondary)
    }

    // MARK: - Text
    /// The whole line, for VoiceOver.
    static func text(for definition: ExerciseDefinition, isYours: Bool) -> String {
        let summary = summary(of: definition, listedUnder: nil)
        return isYours ? "Yours, \(summary)" : summary
    }

    private static func summary(of definition: ExerciseDefinition, listedUnder muscle: MuscleGroup?) -> String {
        definition.detailSummary(listedUnder: muscle) ?? definition.detailSummary ?? "No muscles or equipment"
    }
}
