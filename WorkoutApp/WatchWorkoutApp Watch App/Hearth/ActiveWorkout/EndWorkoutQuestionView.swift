//
//  EndWorkoutQuestionView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - EndWorkoutQuestionView
/// Asks whether to keep a workout that's empty or very short. The sheet's close button goes back to it.
struct EndWorkoutQuestionView: View {

    // MARK: - Properties
    let question: EndWorkoutQuestion
    let onAnswer: (EndWorkoutQuestion.Answer) -> Void

    // MARK: - Body
    var body: some View {
        FittingScrollView {
            VStack {
                VStack(spacing: 4) {
                    Text("Save workout?")
                        .appFont(.title)
                        .foregroundStyle(.textPrimary)

                    Text(question.summary)
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                        .accessibilityLabel(question.spokenSummary)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(WatchAccessibilityID.Controls.endQuestion)

                Button("Save") { onAnswer(.save) }
                    .buttonStyle(.primaryAction)
                    .accessibilityIdentifier(WatchAccessibilityID.Controls.save)

                Button("Discard", role: .destructive) { onAnswer(.discard) }
                    .buttonStyle(.secondaryAction)
                    .accessibilityIdentifier(WatchAccessibilityID.Controls.discard)
            }
            .scenePadding(.horizontal)
        }
    }
}

// MARK: - Previews
#Preview {
    EndWorkoutQuestionView(question: EndWorkoutQuestion(loggedSetCount: 1, elapsedTime: 72)) { _ in }
}
