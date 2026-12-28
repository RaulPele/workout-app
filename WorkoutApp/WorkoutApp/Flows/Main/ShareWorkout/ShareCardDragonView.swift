//
//  ShareCardDragonView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - ShareCardDragonView
/// The dragon on a card, as large as the room he gets and standing at the bottom of it.
struct ShareCardDragonView: View {

    // MARK: - Properties
    let dragon: Dragon
    let pose: DragonPose
    /// `nil` when it couldn't be taken.
    let picture: CGImage?

    // MARK: - Body
    var body: some View {
        Group {
            if let picture {
                Image(decorative: picture, scale: DragonSnapshot.scale)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .offset(x: pose.centering)
            } else {
                DragonStillView(stage: dragon.stage, clothing: dragon.outfit.mainClothing)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

// MARK: - DragonPose
private extension DragonPose {
    /// Moves the picture so that his body is in the middle, not him and his fire together.
    var centering: CGFloat {
        switch self {
        case .flex: 10
        case .flexWithFire: -22
        case .flightWithFire: 12
        case .fireball, .grown: 0
        }
    }
}
