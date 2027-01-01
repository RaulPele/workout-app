//
//  Array+Shortened.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

extension [String] {
    /// "Knees, Hips +2": the first few, then how many more there are.
    func shortened(to count: Int) -> String {
        let shown = prefix(count).joined(separator: ", ")
        return self.count > count ? "\(shown) +\(self.count - count)" : shown
    }
}
