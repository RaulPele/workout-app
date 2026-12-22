//
//  Double+Step.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

extension Double {

    /// The nearest multiple of `step`, such as 82.5 for 82.4 in steps of 0.5.
    func rounded(toMultipleOf step: Double) -> Double {
        (self / step).rounded() * step
    }
}
