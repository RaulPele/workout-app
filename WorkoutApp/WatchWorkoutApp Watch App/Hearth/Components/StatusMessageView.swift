//
//  StatusMessageView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - StatusMessageView
/// A screen that only has something to say: an icon, a title, a short message and, below them, any
/// buttons. Centered when it fits. On a small screen or at a large text size the icon goes first, as it
/// only repeats the title; if that isn't enough the screen scrolls, so nothing is ever cut off.
struct StatusMessageView<Actions: View>: View {

    // MARK: - Properties
    var systemImage: String?
    /// A picture to show instead of the icon where there's room for it.
    var imageName: String?
    let title: String
    let message: String
    /// Identifies the title and message, which VoiceOver reads as one element.
    let accessibilityID: String
    @ViewBuilder var actions: Actions

    // MARK: - Body
    var body: some View {
        let content = StatusMessageContent(
            systemImage: systemImage,
            imageName: imageName,
            title: title,
            message: message,
            accessibilityID: accessibilityID,
            actions: actions
        )

        ViewThatFits(in: .vertical) {
            content

            content.withoutPicture

            // A few points too tall: reach into the bottom margin, as a scroll view does.
            content.withoutPicture
                .padding(.bottom, -10)

            ScrollView {
                content.withoutIcon
            }
            .defaultScrollAnchor(.center, for: .alignment)
            .scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - StatusMessageContent
private struct StatusMessageContent<Actions: View>: View {

    // MARK: - Properties
    var systemImage: String?
    var imageName: String?
    let title: String
    let message: String
    let accessibilityID: String
    let actions: Actions

    /// With the icon in its place.
    var withoutPicture: Self {
        var content = self
        content.imageName = nil
        return content
    }

    var withoutIcon: Self {
        var content = withoutPicture
        content.systemImage = nil
        return content
    }

    // MARK: - Body
    var body: some View {
        VStack {
            VStack(spacing: 4) {
                if let imageName {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 56)
                        .accessibilityHidden(true)
                } else if let systemImage {
                    Image(systemName: systemImage)
                        .font(.title2)
                        .foregroundStyle(.accent)
                        .accessibilityHidden(true)
                }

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
}

// MARK: - Without Actions
extension StatusMessageView where Actions == EmptyView {
    init(systemImage: String, imageName: String? = nil, title: String, message: String, accessibilityID: String) {
        self.init(
            systemImage: systemImage,
            imageName: imageName,
            title: title,
            message: message,
            accessibilityID: accessibilityID
        ) {}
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
