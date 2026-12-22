//
//  StreakHeat+Color.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - StreakHeat
extension StreakHeat {

    /// The heat scale's colours, at the heat of the dragon's own poses.
    private static let colorStops: [(heat: Int, color: Color)] = [
        (0, .heatEmbers), (33, .heatWarm), (66, .heatGold), (85, .heatWhiteHot), (100, .heatBlue)
    ]

    /// The whole scale, from embers to blue.
    static var gradient: Gradient {
        Gradient(stops: colorStops.map { Gradient.Stop(color: $0.color, location: Double($0.heat) / 100) })
    }

    /// The scale's colour at this heat, blended between the two stops around it. For shapes only:
    /// near embers it's too dark for text.
    var color: Color {
        guard let upperIndex = Self.colorStops.firstIndex(where: { value <= $0.heat }) else { return .heatBlue }
        let upper = Self.colorStops[upperIndex]
        guard upperIndex > 0 else { return upper.color }

        let lower = Self.colorStops[upperIndex - 1]
        let progress = Double(value - lower.heat) / Double(upper.heat - lower.heat)
        return lower.color.mix(with: upper.color, by: progress, in: .device)
    }
}
