//
//  ScrollFocusEffect.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - ScrollFocusEffect
/// Dims a card as it scrolls off the screen's edge, and shrinks it slightly unless Reduce Motion is
/// on. It never goes under 75% opacity, so the card's second line stays readable (4.5:1).
struct ScrollFocusEffect: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.scrollTransition(.interactive) { [reduceMotion] effect, phase in
            let distance = abs(phase.value)
            return effect
                .opacity(1 - 0.25 * distance)
                .scaleEffect(reduceMotion ? 1 : 1 - 0.08 * distance)
        }
    }
}

// MARK: - View Extension
extension View {
    /// The gentle focus effect for cards in a vertical `ScrollView`. See `ScrollFocusEffect`.
    func scrollFocusEffect() -> some View {
        modifier(ScrollFocusEffect())
    }
}
