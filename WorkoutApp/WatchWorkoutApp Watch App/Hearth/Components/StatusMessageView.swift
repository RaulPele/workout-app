//
//  StatusMessageView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - StatusMessageView
/// A screen that only has something to say: an icon, a title, a short message and, below them, any
/// buttons. Centered when it fits; it scrolls when it doesn't, so nothing is ever cut off.
struct StatusMessageView<Actions: View>: View {

    // MARK: - Properties
    let systemImage: String
    let title: String
    let message: String
    /// Identifies the title and message, which VoiceOver reads as one element.
    let accessibilityID: String
    @ViewBuilder var actions: Actions

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack {
                VStack(spacing: 4) {
                    Image(systemName: systemImage)
                        .font(.title2)
                        .foregroundStyle(.accent)
                        .accessibilityHidden(true)

                    Text(title)
                        .appFont(.title)
                        .foregroundStyle(.textPrimary)

                    Text(message)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(accessibilityID)

                actions
            }
            .frame(maxWidth: .infinity)
            .scenePadding(.horizontal)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
    }
}

// MARK: - Without Actions
extension StatusMessageView where Actions == EmptyView {
    init(systemImage: String, title: String, message: String, accessibilityID: String) {
        self.init(systemImage: systemImage, title: title, message: message, accessibilityID: accessibilityID) {}
    }
}

// MARK: - Previews
#Preview("Message") {
    StatusMessageView(
        systemImage: "dumbbell.fill",
        title: "No workouts yet",
        message: "Create one on your iPhone and it shows up here.",
        accessibilityID: "preview"
    )
}

#Preview("With an action") {
    StatusMessageView(
        systemImage: "iphone.slash",
        title: "Unable to load",
        message: "Check that your iPhone is nearby.",
        accessibilityID: "preview"
    ) {
        Button("Retry") {}
            .buttonStyle(.primaryAction)
    }
}
