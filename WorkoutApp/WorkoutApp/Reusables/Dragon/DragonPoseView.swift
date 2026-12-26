//
//  DragonPoseView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - DragonPoseView
/// A picture of the dragon in one pose, in everything he has on. `ImageRenderer` can't capture
/// the live `DragonView`, so this is the one for images that get shared. Decorative, so VoiceOver
/// skips it.
struct DragonPoseView: View {

    // MARK: - Properties
    let pose: DragonPose
    let stage: DragonStage
    let outfit: DragonOutfit

    // MARK: - Body
    var body: some View {
        Image("ShareDragon/\(stage.posed.rawValue)-\(pose.rawValue)-\(outfit.imageName)")
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
    }
}

// MARK: - DragonStage
private extension DragonStage {
    /// The stage whose poses are drawn for this one. A finished workout hatches the egg, so there
    /// are none of the egg.
    var posed: DragonStage {
        self == .egg ? .hatchling : drawn
    }
}

// MARK: - DragonOutfit
private extension DragonOutfit {
    /// "cap-scarf", "sweatband", or "bare".
    var imageName: String {
        let worn = [headwear == .none ? nil : headwear.rawValue, neckwear == .none ? nil : neckwear.rawValue]
            .compactMap(\.self)
        return worn.isEmpty ? "bare" : worn.joined(separator: "-")
    }
}

// MARK: - Previews
#Preview("Hatchling") {
    DragonPosePreview(stage: .hatchling)
}

#Preview("Young") {
    DragonPosePreview(stage: .young)
}

// MARK: - DragonPosePreview
/// Every pose in every outfit.
private struct DragonPosePreview: View {
    let stage: DragonStage

    private let outfits = [DragonHeadwear.none, .sweatband, .cap].flatMap { headwear in
        [DragonNeckwear.none, .scarf].map { DragonOutfit(headwear: headwear, neckwear: $0) }
    }

    var body: some View {
        Grid {
            ForEach(outfits, id: \.self) { outfit in
                GridRow {
                    ForEach(DragonPose.allCases) { pose in
                        DragonPoseView(pose: pose, stage: stage, outfit: outfit)
                    }
                }
            }
        }
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
    }
}
