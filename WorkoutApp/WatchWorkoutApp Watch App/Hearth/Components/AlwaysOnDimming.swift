//
//  AlwaysOnDimming.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - AlwaysOnDimming
/// Fades buttons and other secondary content while the wrist is down. The layout stays the same, so
/// nothing jumps when the wrist comes back up.
struct AlwaysOnDimming: ViewModifier {
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    func body(content: Content) -> some View {
        content.opacity(isLuminanceReduced ? 0.4 : 1)
    }
}

// MARK: - View Extension
extension View {
    /// Fades the view in Always On. See `AlwaysOnDimming`.
    func dimmedInAlwaysOn() -> some View {
        modifier(AlwaysOnDimming())
    }
}
