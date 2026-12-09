//
//  StatsRange+Progress.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Foundation

// MARK: - StatsRange
extension StatsRange {

    /// The range as the end of a sentence: "up 9 kg in 8 weeks", "in a year".
    var periodPhrase: String {
        switch self {
        case .fourWeeks: "4 weeks"
        case .eightWeeks: "8 weeks"
        case .sixMonths: "6 months"
        case .oneYear: "a year"
        }
    }

    /// A card's caption: "Last 8 weeks", "Last 12 months".
    var lastPeriodTitle: String {
        switch self {
        case .fourWeeks: "Last 4 weeks"
        case .eightWeeks: "Last 8 weeks"
        case .sixMonths: "Last 6 months"
        case .oneYear: "Last 12 months"
        }
    }
}
