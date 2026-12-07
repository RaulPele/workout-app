//
//  BottomFadeBackground.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - BottomFadeBackground
/// A fade from clear to the screen background behind content pinned to the bottom of a screen
/// (via `safeAreaInset`), so scrolling content slips under it instead of cutting off hard.
private struct BottomFadeBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                LinearGradient(
                    stops: [
                        .init(color: Color.appBackground.opacity(0), location: 0),
                        .init(color: Color.appBackground, location: 0.45)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
    }
}

// MARK: - View Extension
extension View {
    /// Puts a fade to `appBackground` behind content pinned to the bottom of a scrolling screen.
    /// Leave room above the content (top padding) for the fade to show.
    func bottomFadeBackground() -> some View {
        modifier(BottomFadeBackground())
    }
}
