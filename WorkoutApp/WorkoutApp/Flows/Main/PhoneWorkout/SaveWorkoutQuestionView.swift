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

    @Environment(\.dismiss) private var dismiss
    /// The sheet is as high as what's in it.
    @State private var height: CGFloat = 320

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                WorkoutSheetHeaderView { dismiss() }

                VStack(spacing: 24) {
                    VStack(spacing: 6) {
                        Text("Save workout?")
                            .appFont(.largeTitle)
                            .foregroundStyle(.textPrimary)
                            .accessibilityAddTraits(.isHeader)

                        Text(question.summary)
                            .appFont(.body)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                            .accessibilityLabel(question.spokenSummary)
                    }
                    .multilineTextAlignment(.center)

                    VStack(spacing: 10) {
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
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .onGeometryChange(for: CGFloat.self) { geometry in
                geometry.size.height
            } action: { newHeight in
                height = newHeight
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.appBackground)
    }
}

// MARK: - Previews
#Preview {
    Color.appBackground
        .sheet(isPresented: .constant(true)) {
            SaveWorkoutQuestionView(question: EndWorkoutQuestion(loggedSetCount: 1, elapsedTime: 72)) { _ in }
        }
}
