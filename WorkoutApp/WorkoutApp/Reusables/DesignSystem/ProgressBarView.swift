//
//  ProgressBarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - ProgressBarView
/// A thin rounded bar, filled from the leading edge. It grows a little with the text around it,
/// which says the same in words, so VoiceOver skips it.
struct ProgressBarView: View {

    // MARK: - Properties
    /// 0–1.
    let fraction: Double
    var color: Color = .accent
    /// Behind the fill. Clear, to lay one bar over another.
    var track: Color = .track
    var height: CGFloat = 8

    @ScaledMetric(relativeTo: .caption) private var scale: CGFloat = 1

    // MARK: - Body
    var body: some View {
        Capsule()
            .fill(track)
            .overlay {
                ProgressBarFill(fraction: fraction)
                    .fill(color)
            }
            .frame(height: height * min(scale, 2))
            .accessibilityHidden(true)
    }
}

// MARK: - ProgressBarFill
/// The filled part: nothing at zero, and never shorter than it's high above that.
private struct ProgressBarFill: Shape {
    var fraction: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard fraction > 0 else { return Path() }
        let width = max(rect.height, rect.width * min(1, fraction))
        return Capsule().path(in: CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height))
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 16) {
        ForEach([0, 0.01, 0.3, 0.86, 1], id: \.self) { fraction in
            ProgressBarView(fraction: fraction)
        }
        ForEach([8, 25, 50, 66, 85, 100], id: \.self) { heat in
            ProgressBarView(fraction: Double(heat) / 100, color: StreakHeat(value: heat).color)
        }
    }
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
