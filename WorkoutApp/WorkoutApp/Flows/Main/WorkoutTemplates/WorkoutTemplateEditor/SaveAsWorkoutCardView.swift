//
//  SaveAsWorkoutCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SaveAsWorkoutCardView
/// Turns a session into a workout, on Workout complete and in Session detail.
struct SaveAsWorkoutCardView: View {

    // MARK: - Properties
    /// "Keep these 4 exercises to do again."
    let message: String
    let onSave: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: onSave) {
            HStack(spacing: 12) {
                SaveAsWorkoutCardContentView(
                    title: "Save as workout",
                    message: message,
                    systemImage: "bookmark",
                    tint: .textAccent
                )

                Image(systemName: "chevron.right")
                    .appFont(.headline)
                    .foregroundStyle(.textSecondary)
                    .accessibilityHidden(true)
            }
            .cardStyle(padding: CardStyle.rowPadding)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        SaveAsWorkoutCardView(message: "Keep these 4 exercises to do again.") {}
        WorkoutSavedCardView(name: "Back and Arms")
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
