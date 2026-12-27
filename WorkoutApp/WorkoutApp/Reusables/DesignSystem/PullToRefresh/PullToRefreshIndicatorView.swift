//
//  PullToRefreshIndicatorView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import SwiftUI

// MARK: - PullToRefreshIndicatorView
/// A flame in a ring. The ring fills with the pull and the flame lights when letting go would
/// refresh; while refreshing, part of the ring goes round and the flame breathes.
struct PullToRefreshIndicatorView: View {

    // MARK: - Properties
    let model: PullToRefreshModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let size: CGFloat = 34
    private let lineWidth: CGFloat = 3

    private var isLit: Bool {
        model.isArmed || model.isActive
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.track, lineWidth: lineWidth)

            TimelineView(.animation(paused: !model.isActive)) { timeline in
                Circle()
                    .trim(from: 0, to: model.isActive ? 0.3 : model.progress)
                    .stroke(Color.accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .animation(.smooth, value: model.isActive)
                    .rotationEffect(rotation(at: timeline.date))
            }

            Image(systemName: "flame.fill")
                .resizable()
                .scaledToFit()
                .frame(height: size * 0.44)
                .foregroundStyle(isLit ? Color.accent : Color.textDisabled)
                .symbolEffect(.breathe, isActive: model.isActive && !reduceMotion)
                .scaleEffect(isLit || reduceMotion ? 1 : 0.8)
                .animation(.bouncy, value: isLit)
        }
        .frame(width: size, height: size)
        // Animated for a finger that catches the content mid-bounce, with the gap already open.
        .animation(.smooth(duration: 0.2)) { indicator in
            indicator.opacity(model.showsIndicator ? 1 : 0)
        }
        // A tap when letting go would refresh.
        .sensoryFeedback(.impact, trigger: model.isArmed) { _, isArmed in
            isArmed
        }
        .accessibilityHidden(true)
    }

    // MARK: - Private Methods
    /// From the top, a turn a second while refreshing.
    private func rotation(at date: Date) -> Angle {
        let turns = model.isActive ? max(0, date.timeIntervalSince(model.refreshStart)) : 0
        return .degrees(-90 + 360 * turns.truncatingRemainder(dividingBy: 1))
    }
}
