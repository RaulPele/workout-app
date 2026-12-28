//
//  SaveWorkoutQuestionView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - SaveWorkoutQuestionView
/// Asked before ending a workout with little or nothing in it. Closing it goes back to the workout.
struct SaveWorkoutQuestionView: View {

    // MARK: - Properties
    let question: EndWorkoutQuestion
    let onAnswer: (EndWorkoutQuestion.Answer) -> Void

    // MARK: - Body
    var body: some View {
        WorkoutQuestionSheet(
            title: "Save workout?",
            message: question.summary,
            spokenMessage: question.spokenSummary
        ) {
            Button("Save") { onAnswer(.save) }
                .buttonStyle(.filled)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.saveWorkout)

            Button("Discard") { onAnswer(.discard) }
                .buttonStyle(ButtonStyles.Filled(
                    foregroundColor: .danger,
                    backgroundColor: .surface,
                    borderColor: .border
                ))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.discardWorkout)
        }
    }
}

// MARK: - Previews
#Preview {
    Color.appBackground
        .sheet(isPresented: .constant(true)) {
            SaveWorkoutQuestionView(question: EndWorkoutQuestion(loggedSetCount: 1, elapsedTime: 72)) { _ in }
        }
}
