//
//  EmptyStateView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - EmptyStateView
/// Shared empty and error state: icon, title, one-line message and an optional action.
struct EmptyStateView: View {

    // MARK: - Properties
    let title: String
    let message: String
    let systemImage: String
    var actionTitle: String?
    var action: (() -> Void)?

    // MARK: - Body
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: systemImage)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.accent)
                .frame(width: 72, height: 72)
                .background(Color.surface, in: .circle)
                .overlay {
                    Circle().strokeBorder(Color.border, lineWidth: 1)
                }
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text(title)
                    .appFont(.title)
                    .foregroundStyle(.textPrimary)

                Text(message)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.filled)
                    .fixedSize()
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Previews
#Preview {
    EmptyStateView(
        title: "Build your first workout",
        message: "Workouts you create here sync to your Apple Watch.",
        systemImage: "dumbbell",
        actionTitle: "New Workout",
        action: {}
    )
    .background(Color.appBackground)
}
