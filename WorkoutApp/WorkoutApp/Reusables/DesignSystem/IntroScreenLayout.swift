//
//  IntroScreenLayout.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - IntroScreenLayout
/// The layout of the full-screen steps before the app, such as sign-in and the Apple Health
/// permission: a picture or a glowing icon, a title, a short message and optional content (feature rows),
/// centred on screen, with the screen's button and an optional caption pinned to the bottom.
/// The content scrolls under the button when it doesn't fit, e.g. at large text sizes.
struct IntroScreenLayout<Hero: View, Content: View, Footer: View>: View {

    // MARK: - Properties
    let title: String
    let message: String
    /// A short line under the button, e.g. where workouts are saved.
    var caption: String?
    /// The picture at the top.
    @ViewBuilder let hero: Hero
    @ViewBuilder let content: Content
    /// The screen's button.
    @ViewBuilder let footer: Footer

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(spacing: 10) {
                    hero

                    Text(title)
                        .appFont(.display)
                        .foregroundStyle(.textPrimary)
                        .accessibilityAddTraits(.isHeader)

                    Text(message)
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                }
                .multilineTextAlignment(.center)

                content
            }
            .padding(24)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Centres the content while it fits, and scrolls from the top once it doesn't.
        .defaultScrollAnchor(.center, for: .alignment)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                footer

                if let caption {
                    Text(caption)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 8)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
            .bottomFadeBackground()
        }
        .background(Color.appBackground)
    }
}

// MARK: - Initializers
extension IntroScreenLayout where Hero == IntroHeroView, Content == EmptyView {
    /// An intro screen with just a glowing icon, title, message and button.
    init(
        systemImage: String,
        title: String,
        message: String,
        caption: String? = nil,
        @ViewBuilder footer: () -> Footer
    ) {
        self.init(
            title: title,
            message: message,
            caption: caption,
            hero: { IntroHeroView(systemImage: systemImage) },
            content: { EmptyView() },
            footer: footer
        )
    }
}

// MARK: - Previews
#Preview("With content") {
    IntroScreenLayout(
        title: "Welcome",
        message: "A short line about the app.",
        caption: "A caption under the button."
    ) {
        DragonView(dragon: Dragon(stage: .egg, heat: StreakHeat(value: 50)), size: 250)
    } content: {
        VStack(alignment: .leading, spacing: 14) {
            FeatureRowView(title: "Build your own workouts", systemImage: "dumbbell")
            FeatureRowView(title: "Train from your iPhone or Apple Watch", systemImage: "applewatch")
        }
        .padding(.horizontal, 8)
    } footer: {
        Button("Continue") {}
            .buttonStyle(.filled)
    }
}

#Preview("Button only") {
    IntroScreenLayout(
        systemImage: "heart.fill",
        title: "Allow access",
        message: "A short line about why."
    ) {
        Button("Continue") {}
            .buttonStyle(.filled)
    }
}
