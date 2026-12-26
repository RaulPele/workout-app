//
//  PhoneWorkoutFailedView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneWorkoutFailedView
/// The workout couldn't start, or couldn't be saved to Apple Health.
struct PhoneWorkoutFailedView: View {

    // MARK: - Properties
    let title: String
    let message: String
    let actionTitle: String
    let onAction: () -> Void
    /// Shows Back under the action.
    var onBack: (() -> Void)?

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                EmptyStateView(title: title, message: message, systemImage: "exclamationmark.triangle")

                VStack(spacing: 10) {
                    Button(actionTitle, action: onAction)
                        .buttonStyle(.filled)
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.failedAction)

                    if let onBack {
                        Button("Back", action: onBack)
                            .buttonStyle(ButtonStyles.Filled(
                                foregroundColor: .textPrimary,
                                backgroundColor: .surface,
                                borderColor: .border
                            ))
                    }
                }
                .padding(.horizontal, 32)
            }
            .padding(.bottom, 32)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
    }
}
