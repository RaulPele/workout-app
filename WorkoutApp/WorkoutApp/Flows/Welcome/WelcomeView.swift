//
//  WelcomeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 23.12.2026.
//

import SwiftUI

// MARK: - WelcomeView
/// The first screen on a new iPhone: what the app does, and the dragon's egg. Signing in is optional and
/// lives on the Account screen.
struct WelcomeView: View {

    // MARK: - Properties
    let onContinue: () -> Void

    // MARK: - Body
    var body: some View {
        IntroScreenLayout(
            title: "Meet your training partner",
            message: "Finish your first workout and he hatches. Keep training and he grows with you.",
            caption: "Your workouts are saved to Apple Health."
        ) {
            WelcomeEggView()
        } content: {
            VStack(alignment: .leading, spacing: 14) {
                FeatureRowView(title: "Build your own workouts", systemImage: "dumbbell")
                FeatureRowView(title: "Train from your iPhone or Apple Watch", systemImage: "applewatch")
                FeatureRowView(title: "Track every set, PR and trend", systemImage: "chart.xyaxis.line")
            }
            .padding(.horizontal, 8)
        } footer: {
            Button("Get started", action: onContinue)
                .buttonStyle(.filled)
        }
    }
}

// MARK: - WelcomeEggView
/// The dragon before the first workout: an egg, wearing nothing yet, with his eyes in the crack.
private struct WelcomeEggView: View {
    private let dragon = Dragon(
        stage: .egg,
        heat: StreakHeat(value: 50),
        outfit: DragonOutfit(headwear: .none, neckwear: .none)
    )

    var body: some View {
        DragonView(dragon: dragon, size: 300, isPokable: true)
            // The egg is shorter than a grown dragon: this takes back the room above him.
            .padding(.top, -70)
            .background {
                DragonGlowView(heat: dragon.heat, opacity: 0.18)
                    .frame(width: 470, height: 420)
            }
    }
}

// MARK: - Previews
#Preview {
    WelcomeView {}
}
