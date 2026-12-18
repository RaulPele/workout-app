//
//  SparklineView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import SwiftUI

// MARK: - SparklineView
/// A small trend line with no axes, as on the boards' "Volume per session" and "Recently trained":
/// equally spaced values joined in `accentMuted`, the last one marked with an accent dot. It's
/// scaled between the lowest and highest value, so a small change still shows; equal values draw
/// a level line through the middle. One value draws the dot alone.
///
/// It has no size of its own: give it a frame. VoiceOver skips it, so the view around it should
/// say what it shows.
struct SparklineView: View {

    // MARK: - Properties
    /// Oldest first.
    let values: [Double]
    var lineWidth: CGFloat = 2
    /// The end dot's diameter, without its ring.
    var dotSize: CGFloat = 8

    /// The ring around the end dot, in the card's own fill, so it stands off the line.
    private let ringWidth: CGFloat = 2

    // MARK: - Body
    var body: some View {
        Canvas { context, size in
            // Inset by the dot and its ring, so the end dot isn't clipped at the edges.
            let inset = dotSize / 2 + ringWidth / 2
            let plot = CGRect(origin: .zero, size: size).insetBy(dx: inset, dy: inset)
            let points = Self.points(for: values, in: plot)
            guard let last = points.last else { return }

            if points.count > 1 {
                var line = Path()
                line.addLines(points)
                context.stroke(
                    line,
                    with: .color(.accentMuted),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                )
            }

            let dot = Path(ellipseIn: CGRect(
                x: last.x - dotSize / 2,
                y: last.y - dotSize / 2,
                width: dotSize,
                height: dotSize
            ))
            context.fill(dot, with: .color(.accent))
            context.stroke(dot, with: .color(.surface), lineWidth: ringWidth)
        }
        .accessibilityHidden(true)
    }

    // MARK: - Private Methods
    /// The values spread evenly across `rect`, lowest at the bottom and highest at the top. A
    /// single value sits at the trailing edge, where the latest value always ends.
    private static func points(for values: [Double], in rect: CGRect) -> [CGPoint] {
        guard let lowest = values.min(), let highest = values.max() else { return [] }
        let range = highest - lowest
        let step = values.count > 1 ? rect.width / CGFloat(values.count - 1) : 0

        return values.enumerated().map { index, value in
            let x = values.count > 1 ? rect.minX + CGFloat(index) * step : rect.maxX
            let fraction = range > 0 ? (value - lowest) / range : 0.5
            return CGPoint(x: x, y: rect.maxY - CGFloat(fraction) * rect.height)
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(alignment: .leading, spacing: 20) {
        SparklineView(values: [5.6, 5.8, 5.6, 6.0, 6.1, 6.0, 6.3, 6.4])
            .frame(height: 44)
        SparklineView(values: [84, 85, 87, 86, 88, 90, 90, 91])
            .frame(width: 56, height: 26)
        SparklineView(values: [12, 12, 12])
            .frame(width: 56, height: 26)
        SparklineView(values: [96])
            .frame(width: 56, height: 26)
    }
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
