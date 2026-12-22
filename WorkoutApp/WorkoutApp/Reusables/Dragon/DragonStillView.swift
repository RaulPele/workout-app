//
//  DragonStillView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - DragonStillView
/// A picture of the dragon at one stage, wearing one thing or nothing: for the wardrobe, the
/// stages he's been through, and when he can't be animated. Decorative, so VoiceOver skips it.
struct DragonStillView: View {

    // MARK: - Properties
    let stage: DragonStage
    let clothing: DragonClothing?

    // MARK: - Body
    var body: some View {
        Image("Dragon/\(stage.drawn.rawValue)-\(clothing?.rawValue ?? "bare")")
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
    }
}

// MARK: - Previews
#Preview {
    Grid {
        ForEach([DragonStage.egg, .hatchling, .young]) { stage in
            GridRow {
                DragonStillView(stage: stage, clothing: nil)
                ForEach(DragonClothing.allCases) { clothing in
                    DragonStillView(stage: stage, clothing: clothing)
                }
            }
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
