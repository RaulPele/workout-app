//
//  EmptyStateView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - EmptyStateView
/// Shared empty and error state: an icon or another picture, title, one-line message and an
/// optional action.
struct EmptyStateView<Picture: View>: View {

    // MARK: - Properties
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?
    /// What's above the title.
    @ViewBuilder let picture: Picture

    // MARK: - Body
    var body: some View {
        VStack(spacing: 20) {
            picture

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

// MARK: - Initializers
extension EmptyStateView where Picture == EmptyStateIconView {
    /// An empty state with an icon in a circle.
    init(
        title: String,
        message: String,
        systemImage: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.init(title: title, message: message, actionTitle: actionTitle, action: action) {
            EmptyStateIconView(systemImage: systemImage)
        }
    }
}

// MARK: - EmptyStateIconView
/// The icon in a circle above an empty state's title.
struct EmptyStateIconView: View {
    let systemImage: String

    var body: some View {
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
    }
}

// MARK: - Previews
#Preview {
    EmptyStateView(
        title: "Build your first workout",
        message: "Pick exercises, sets and reps, then start it here or on your Apple Watch.",
        systemImage: "dumbbell",
        actionTitle: "New Workout",
        action: {}
    )
    .background(Color.appBackground)
}
