//
//  UnfinishedWorkoutQuestionView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - UnfinishedWorkoutQuestionView
/// Offers a workout that was still open when the app closed. Closing it means "not now": the sets are kept.
/// Discard asks first, because it deletes them for good.
struct UnfinishedWorkoutQuestionView: View {

    // MARK: - Properties
    let question: UnfinishedWorkoutQuestion
    let onAnswer: (UnfinishedWorkoutQuestion.Answer) -> Void

    @State private var isConfirmingDiscard = false

    // MARK: - Body
    var body: some View {
        WorkoutQuestionSheet(
            title: "Unfinished workout",
            message: question.message,
            messageID: PhoneWorkoutAccessibilityID.unfinishedMessage
        ) {
            Button("Resume") { onAnswer(.resume) }
                .buttonStyle(.filled)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.resumeUnfinished)

            Button("Discard") { isConfirmingDiscard = true }
                .buttonStyle(ButtonStyles.Filled(
                    foregroundColor: .danger,
                    backgroundColor: .surface,
                    borderColor: .border
                ))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.discardUnfinished)
        }
        .alert("Discard workout?", isPresented: $isConfirmingDiscard) {
            Button("Cancel", role: .cancel) {}
            Button("Discard", role: .destructive) { onAnswer(.discard) }
        } message: {
            Text(question.discardMessage)
        }
    }
}

// MARK: - Previews
#Preview {
    var progress = WorkoutProgress(template: SampleHistory.preview.templates[0], startDate: .now)
    _ = progress.logSet(reps: 6, weight: 80, at: .now)

    return Color.appBackground
        .sheet(isPresented: .constant(true)) {
            UnfinishedWorkoutQuestionView(question: UnfinishedWorkoutQuestion(progress: progress)) { _ in }
        }
}
