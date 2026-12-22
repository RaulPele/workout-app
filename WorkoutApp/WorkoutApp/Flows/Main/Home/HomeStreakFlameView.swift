//
//  HomeStreakFlameView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - HomeStreakFlameView
/// The flame on the streak card, with a glow behind it while it's lit. It stands in for the dragon.
struct HomeStreakFlameView: View {

    // MARK: - Properties
    let isLit: Bool

    @ScaledMetric(relativeTo: .title) private var flameHeight: CGFloat = 60

    // MARK: - Body
    var body: some View {
        Image(systemName: "flame.fill")
            .resizable()
            .scaledToFit()
            .frame(height: min(flameHeight, 96))
            .foregroundStyle(isLit ? Color.accent : Color.textDisabled)
            .frame(width: 88)
            .background {
                RadialGradient(
                    colors: [Color.accent.opacity(isLit ? 0.22 : 0), Color.accent.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 90
                )
                .frame(width: 180, height: 180)
            }
            .accessibilityHidden(true)
    }
}
