//
//  RefreshableScrollView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import SwiftUI

// MARK: - RefreshableScrollView
/// A vertical scroll view with the app's own pull to refresh, in place of `ScrollView` and
/// `.refreshable`. Pull past the threshold and let go: the content settles below the indicator
/// while `onRefresh` runs, then slides back.
///
/// The refresh starts on release, never under the finger, and the scroll view's insets stay as
/// they are (see `PullToRefreshLayout`), so nothing jumps even when `onRefresh` returns at once.
/// Modifiers for scroll views, such as `onScrollGeometryChange`, work on it as usual.
struct RefreshableScrollView<Content: View>: View {

    // MARK: - Properties
    let onRefresh: () async -> Void
    @ViewBuilder let content: Content

    @State private var model = PullToRefreshModel()

    // MARK: - Body
    var body: some View {
        ScrollView {
            // One view, however many `content` has, so there's one indicator.
            VStack(spacing: 0) {
                content
            }
            .modifier(PullToRefreshModifier(model: model))
        }
        // Short content must still pull.
        .scrollBounceBehavior(.always)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.pull
        } action: { _, pull in
            model.updatePull(pull)
        }
        .onScrollPhaseChange { oldPhase, newPhase, context in
            model.isDragging = newPhase == .interacting
            if oldPhase == .interacting, newPhase != .interacting {
                model.release(at: context.geometry.pull, action: onRefresh)
            }
        }
        // VoiceOver can't pull.
        .accessibilityAction(named: "Refresh") {
            model.refresh(action: onRefresh)
        }
    }
}

// MARK: - PullToRefreshModifier
/// Reads the model here rather than in the scroll view's body, so a refresh starting or ending
/// redraws the gap and the indicator, not the whole screen.
private struct PullToRefreshModifier: ViewModifier {
    let model: PullToRefreshModel

    func body(content: Content) -> some View {
        content.modifier(PullToRefreshLayout(
            hold: model.hold,
            releasePull: model.releasePull,
            indicator: PullToRefreshIndicatorView(model: model)
        ))
    }
}

// MARK: - ScrollGeometry
private extension ScrollGeometry {
    /// How far the content is pulled below its resting place; 0 when it isn't.
    var pull: CGFloat {
        max(0, -(contentOffset.y + contentInsets.top))
    }
}

// MARK: - Previews
#Preview("Returns at once") {
    RefreshableScrollView(onRefresh: {}) {
        VStack(spacing: 12) {
            ForEach(1..<12) { number in
                Text("Workout \(number)")
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                    .cardStyle()
            }
        }
        .padding(20)
    }
    .background(Color.appBackground)
}

#Preview("Takes 3 seconds") {
    RefreshableScrollView {
        try? await Task.sleep(for: .seconds(3))
    } content: {
        Text("Short content")
            .appFont(.headline)
            .foregroundStyle(.textPrimary)
            .cardStyle()
            .padding(20)
    }
    .background(Color.appBackground)
}
