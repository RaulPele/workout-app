//
//  DragonGlowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - DragonGlowView
/// The soft light around the dragon, in the colour his heart burns.
struct DragonGlowView: View {

    // MARK: - Properties
    let heat: StreakHeat
    var opacity = 0.28

    // MARK: - Body
    var body: some View {
        EllipticalGradient(colors: [heat.color.opacity(opacity), heat.color.opacity(0)])
            .animation(.easeInOut, value: heat)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
