//
//  IntroHeroView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - IntroHeroView
/// The picture at the top of an intro screen: an accent symbol in a circle, lit by a soft accent
/// glow that spreads well past it. Decorative, so VoiceOver skips it.
struct IntroHeroView: View {

    // MARK: - Properties
    let systemImage: String

    // MARK: - Body
    var body: some View {
        Image(systemName: systemImage)
            .resizable()
            .scaledToFit()
            .frame(width: 52, height: 52)
            .foregroundStyle(.accent)
            .frame(width: 120, height: 120)
            .background(Color.surface, in: .circle)
            .overlay {
                Circle().strokeBorder(Color.accent.opacity(0.35), lineWidth: 1)
            }
            .shadow(color: Color.accent.opacity(0.35), radius: 32)
            .background {
                // The boards' glow: a wide ellipse fading out from the accent at 18%.
                EllipticalGradient(colors: [Color.accent.opacity(0.18), Color.accent.opacity(0)])
                    .frame(width: 470, height: 420)
                    .allowsHitTesting(false)
            }
            .padding(.bottom, 26)
            .accessibilityHidden(true)
    }
}

// MARK: - Previews
#Preview {
    IntroHeroView(systemImage: "flame.fill")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
}
