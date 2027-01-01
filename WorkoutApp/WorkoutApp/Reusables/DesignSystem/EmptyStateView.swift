//
//  EmptyStateView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - EmptyStateView
/// Shared empty and error state: an icon or another picture, title, one-line message and an
/// optional action, with room for a second one under it.
struct EmptyStateView<Picture: View>: View {

    // MARK: - Properties
    let title: String
    let message: String
    var actionTitle: String?
    /// An icon before `actionTitle`.
    var actionSystemImage: String?
    var action: (() -> Void)?
    var secondaryActionTitle: String?
    var secondaryAction: (() -> Void)?
    /// What's above the title.
    @ViewBuilder let picture: Picture

    private var hasActions: Bool {
        actionTitle != nil && action != nil || secondaryActionTitle != nil && secondaryAction != nil
    }

    // MARK: - Body
    var body: some View {
        let actions = VStack(spacing: 10) {
            if let actionTitle, let action {
                Button(action: action) {
                    if let actionSystemImage {
                        Label(actionTitle, systemImage: actionSystemImage)
                    } else {
                        Text(actionTitle)
                    }
                }
                .buttonStyle(.filled)
            }
            if let secondaryActionTitle, let secondaryAction {
                Button(secondaryActionTitle, action: secondaryAction)
                    .buttonStyle(ButtonStyles.Filled(
                        foregroundColor: .textPrimary,
                        backgroundColor: .surface,
                        borderColor: .border
                    ))
            }
        }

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

            if hasActions {
                // As wide as the longest title, unless that doesn't fit.
                ViewThatFits(in: .horizontal) {
                    actions.fixedSize()
                    actions
                }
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
        actionSystemImage: String? = nil,
        action: (() -> Void)? = nil,
        secondaryActionTitle: String? = nil,
        secondaryAction: (() -> Void)? = nil
    ) {
        self.init(
            title: title,
            message: message,
            actionTitle: actionTitle,
            actionSystemImage: actionSystemImage,
            action: action,
            secondaryActionTitle: secondaryActionTitle,
            secondaryAction: secondaryAction
        ) {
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
