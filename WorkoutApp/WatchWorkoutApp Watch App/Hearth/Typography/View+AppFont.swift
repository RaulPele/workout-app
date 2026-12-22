//
//  View+AppFont.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - AppFontModifier
private struct AppFontModifier: ViewModifier {
    let style: AppTextStyle

    @Environment(\.fontResolutionContext) private var fontResolutionContext
    @Environment(\.legibilityWeight) private var legibilityWeight

    func body(content: Content) -> some View {
        content.font(style.font(in: fontResolutionContext, legibilityWeight: legibilityWeight))
    }
}

// MARK: - View Extension
extension View {
    /// Sets the font to a style from the Watch's Hearth type scale.
    func appFont(_ style: AppTextStyle) -> some View {
        modifier(AppFontModifier(style: style))
    }
}
