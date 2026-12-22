//
//  Font+BricolageGrotesque.swift
//  WorkoutApp
//
//  Created by Raul Pele on 07.12.2026.
//

import CoreText
import SwiftUI

// MARK: - Font Extension
/// Compiled into both the iPhone and Watch targets.
extension Font {
    /// Bricolage Grotesque (bundled variable font) at an exact weight, with its optical size set to
    /// the point size. SwiftUI's `.weight(_:)` would snap to the font's 14 pt or 96 pt optical size,
    /// which looks cramped at title sizes, so the axes are set directly.
    static func bricolageGrotesque(size: CGFloat, weight: CGFloat) -> Font {
        let descriptor = CTFontDescriptorCreateWithAttributes([
            kCTFontFamilyNameAttribute: "Bricolage Grotesque",
            kCTFontVariationAttribute: [
                VariationAxis.weight: min(max(weight, 200), 800),
                VariationAxis.opticalSize: min(max(size, 12), 96)
            ]
        ] as CFDictionary)
        return Font(CTFontCreateWithFontDescriptor(descriptor, size, nil))
    }

    // MARK: - Private
    /// OpenType axis tags as the four-character integers Core Text expects.
    private enum VariationAxis {
        static let weight = 0x7767_6874 // 'wght'
        static let opticalSize = 0x6F70_737A // 'opsz'
    }
}
