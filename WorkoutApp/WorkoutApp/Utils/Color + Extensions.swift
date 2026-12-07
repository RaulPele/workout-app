//
//  Color + Utils.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.05.2023.
//

import Foundation
import SwiftUI

// MARK: - Watch-only color aliases
// This file is compiled only into the Watch target. The iPhone app gets its Hearth color names
// (`appBackground`, `surface`, `textPrimary`, `accent`, ...) generated from its own asset catalog.
// The Watch keeps its own asset catalog and these old names until it gets the Hearth restyle;
// delete this file then.
extension Color {
    // MARK: - Legacy names used by the Watch screens
    static let background = Color(.appBackground)
    static let surface = Color(.appSurface)
    static let surface2 = Color(.appSurface2)
    static let primaryColor = Color(.appPrimary)
    static let buttonBackground = Color(.appPrimary)
    static let buttonForeground = Color(.onPrimary)
    static let divider = Color(.appDivider)

    // MARK: - Hearth names used by files shared with the iPhone target
    /// Used by `ActivityIndicator`, which both targets compile.
    static let textPrimary = Color(.onBackground)
}
