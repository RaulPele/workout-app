//
//  AvailableEquipment.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - AvailableEquipment
/// What the user said they can train with.
struct AvailableEquipment: Codable, Hashable {

    // MARK: - Kind
    enum Kind: String, Codable, CaseIterable, Hashable {
        case fullGym
        case some
        case none
    }

    // MARK: - Properties
    var kind: Kind = .fullGym
    /// Picked under "Some equipment", and kept while another kind is chosen.
    var picks: Set<TrainingEquipment> = []

    // MARK: - Computed Properties
    var equipment: Set<TrainingEquipment> {
        switch kind {
        case .fullGym: .fullGym
        case .some: picks
        case .none: .noEquipment
        }
    }

    /// "Full gym", "Dumbbells, Bench +2" or "No equipment".
    var summary: String {
        switch kind {
        case .fullGym: "Full gym"
        case .some where !picks.isEmpty:
            TrainingEquipment.choices.filter(picks.contains).map(\.displayName).shortened(to: 2)
        case .some, .none: "No equipment"
        }
    }
}
