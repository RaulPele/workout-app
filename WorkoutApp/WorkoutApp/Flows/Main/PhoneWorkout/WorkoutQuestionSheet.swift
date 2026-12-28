//
//  WorkoutQuestionSheet.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutQuestionSheet
/// A question about a workout, in a sheet as high as what's in it: Close, the question, and its answers.
struct WorkoutQuestionSheet<Answers: View>: View {

    // MARK: - Properties
    let title: String
    let message: String
    /// What VoiceOver says instead of `message`.
    var spokenMessage: String?
    var messageID = ""
    @ViewBuilder let answers: Answers

    @Environment(\.dismiss) private var dismiss
    @State private var height: CGFloat = 320

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                WorkoutSheetHeaderView { dismiss() }

                VStack(spacing: 24) {
                    VStack(spacing: 6) {
                        Text(title)
                            .appFont(.largeTitle)
                            .foregroundStyle(.textPrimary)
                            .accessibilityAddTraits(.isHeader)

                        Text(message)
                            .appFont(.body)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                            .accessibilityLabel(spokenMessage ?? message)
                            .accessibilityIdentifier(messageID)
                    }
                    .multilineTextAlignment(.center)

                    VStack(spacing: 10) {
                        answers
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
