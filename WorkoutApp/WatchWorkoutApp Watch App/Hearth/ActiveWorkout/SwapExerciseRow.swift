//
//  SwapExerciseRow.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - SwapExerciseRow
/// An exercise to swap to. The whole card is one button.
struct SwapExerciseRow: View {

    // MARK: - Properties
    let exercise: Exercise
    let action: () -> Void

    private var setsText: String {
        "\(exercise.numberOfSets) \(exercise.numberOfSets == 1 ? "set" : "sets")"
    }

    private var repsText: String {
        "\(exercise.setData.reps) \(exercise.setData.reps == 1 ? "rep" : "reps")"
    }

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text("\(setsText) · \(repsText)")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 22))
        .tint(.surface)
        .accessibilityLabel(exercise.name)
        .accessibilityValue("\(setsText), \(repsText)")
        .accessibilityHint("Does this exercise now")
    }
}
