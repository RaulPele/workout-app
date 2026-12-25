//
//  PullToRefreshLayout.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import SwiftUI

// MARK: - PullToRefreshLayout
/// Holds a gap open above a scroll view's content while it refreshes, with the indicator in the
/// middle of it.
///
/// The gap is an offset worked out from the scroll position as each frame is drawn, not a content
/// inset: changing the inset mid-bounce makes the scroll view jump. From `releasePull` the gap
/// eases down to `gapHeight` with the scroll view's own bounce, so letting go looks continuous.
struct PullToRefreshLayout<Indicator: View>: ViewModifier, Animatable {

    // MARK: - Properties
    /// How much of the gap is held open, 0–1.
    var hold: CGFloat
    let releasePull: CGFloat
    let indicator: Indicator

    var animatableData: CGFloat {
        get { hold }
        set { hold = newValue }
    }

    // MARK: - Body
    func body(content: Content) -> some View {
        let gap = PullToRefreshGap(hold: hold, releasePull: releasePull)

        content
            .visualEffect { effect, geometry in
                effect.offset(y: gap.held(at: geometry.pull))
            }
            .overlay(alignment: .top) {
                indicator
                    .frame(height: PullToRefreshGap.height)
                    .visualEffect { effect, geometry in
                        let pull = geometry.pull
                        let visibility = gap.visibility(at: pull)
                        return effect
                            .scaleEffect(0.6 + 0.4 * visibility)
                            .opacity(visibility)
                            // From the top of the content to the middle of the gap above it.
                            .offset(y: (gap.held(at: pull) - pull - PullToRefreshGap.height) / 2)
                    }
            }
    }
}

// MARK: - PullToRefreshGap
/// The space between the top of the scroll view and its content.
private struct PullToRefreshGap {
    /// Its height while refreshing.
    static let height: CGFloat = 60
    /// Below this the indicator doesn't fit, so it's hidden.
    static let hiddenHeight: CGFloat = 20

    let hold: CGFloat
    let releasePull: CGFloat

    /// What's added to the pull: nothing at `releasePull` and beyond, all of it at rest.
    func held(at pull: CGFloat) -> CGFloat {
        Self.height * hold * max(0, 1 - pull / releasePull)
    }

    /// The indicator's opacity, 0–1, as the gap opens.
    func visibility(at pull: CGFloat) -> CGFloat {
        let gap = pull + held(at: pull)
        return min(1, max(0, (gap - Self.hiddenHeight) / (Self.height - Self.hiddenHeight)))
    }
}

// MARK: - GeometryProxy
private extension GeometryProxy {
    /// How far the scroll view's content is pulled below its resting place, for a view at its top.
    var pull: CGFloat {
        max(0, frame(in: .scrollView).minY)
    }
}
