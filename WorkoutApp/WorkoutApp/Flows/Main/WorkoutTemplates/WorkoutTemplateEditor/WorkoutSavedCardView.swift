//
//  WorkoutSavedCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - WorkoutSavedCardView
/// Takes the place of `SaveAsWorkoutCardView` on Workout complete once the workout is saved.
struct WorkoutSavedCardView: View {

    // MARK: - Properties
    let name: String

    // MARK: - Body
    var body: some View {
        SaveAsWorkoutCardContentView(
            title: "Saved as \(name)",
            message: "You'll find it in Workouts.",
            systemImage: "checkmark",
            tint: .success
        )
        .cardStyle(padding: CardStyle.rowPadding)
        .accessibilityElement(children: .combine)
    }
}
