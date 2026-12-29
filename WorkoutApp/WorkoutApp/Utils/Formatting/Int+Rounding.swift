//
//  Int+Rounding.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

extension Int {
    /// For minutes that are an estimate: "about 45", never "about 43".
    var roundedToFive: Int {
        Swift.max(5, Int((Double(self) / 5).rounded()) * 5)
    }
}
