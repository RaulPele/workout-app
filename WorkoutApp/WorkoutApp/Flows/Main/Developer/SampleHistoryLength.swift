//
//  SampleHistoryLength.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import Foundation

// MARK: - SampleHistoryLength
/// How much sample history the developer screen adds.
enum SampleHistoryLength: Int, CaseIterable, Identifiable {
    case fourWeeks = 4
    case twelveWeeks = 12
    case oneYear = 52

    // MARK: - Properties
    var id: Self { self }

    var weeks: Int { rawValue }

    var title: String {
        switch self {
        case .fourWeeks: "4 weeks"
        case .twelveWeeks: "12 weeks"
        case .oneYear: "1 year"
        }
    }
}
#endif
