//
//  HeatBand.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - HeatBand
/// The named parts of the heat scale. Warm and gold sit around the dragon's own warm (33) and gold
/// (66) poses; white-hot starts at its pose (85), and only full heat is blue.
enum HeatBand: String, CaseIterable, Identifiable, Sendable {
    /// 0–19
    case embers
    /// 20–44
    case warm
    /// 45–84
    case gold
    /// 85–99
    case whiteHot
    /// 100
    case blue

    // MARK: - Properties
    var id: Self { self }

    /// "Embers", "Warm", "Gold", "White-hot", "Blue".
    var title: String {
        switch self {
        case .embers: "Embers"
        case .warm: "Warm"
        case .gold: "Gold"
        case .whiteHot: "White-hot"
        case .blue: "Blue"
        }
    }

    /// How the flame looks: "Burning gold".
    var flameText: String {
        switch self {
        case .embers: "Down to embers"
        case .warm: "Glowing warm"
        case .gold: "Burning gold"
        case .whiteHot: "Burning white-hot"
        case .blue: "Blue flame"
        }
    }

    // MARK: - Initializers
    /// The band `heat` (0–100) falls in.
    init(heat: Int) {
        self = switch heat {
        case ..<20: .embers
        case ..<45: .warm
        case ..<85: .gold
        case ..<100: .whiteHot
        default: .blue
        }
    }
}
