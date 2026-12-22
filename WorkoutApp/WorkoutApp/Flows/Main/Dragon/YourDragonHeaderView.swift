//
//  YourDragonHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - YourDragonHeaderView
/// The dragon in his own light, with his stage and how he burns under him.
struct YourDragonHeaderView: View {

    // MARK: - Properties
    let content: YourDragonContent
    let reaction: DragonReaction?

    // MARK: - Body
    var body: some View {
        VStack(spacing: 14) {
            DragonView(dragon: content.dragon, size: 230, reaction: reaction, isPokable: true)
                .background {
                    DragonGlowView(heat: content.dragon.heat)
                        .frame(width: 340, height: 290)
                }

            VStack(spacing: 2) {
                Text(content.dragon.stage.title)
                    .appFont(.largeTitle)
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text(content.moodText)
                    .appFont(.body)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
