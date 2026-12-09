//
//  ExerciseChartValueLabel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseChartValueLabel
/// The latest value's label ("96 kg"), drawn over the chart next to its dot. It sits above the dot
/// and ends just past it, so it runs back into the plot, and it moves to the dot's left when there's
/// no room above. It never leaves the plot's bounds.
struct ExerciseChartValueLabel: View {

    // MARK: - Properties
    nonisolated static let dotSize: CGFloat = 12

    let text: String
    /// The dot's centre, in the overlay's coordinates.
    let point: CGPoint
    /// The plot area, in the overlay's coordinates.
    let bounds: CGRect

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .topLeading) {
            Text(text)
                .appFont(.caption)
                .bold()
                .monospacedDigit()
                .foregroundStyle(.textPrimary)
                .fixedSize()
                .alignmentGuide(.leading) { [point, bounds] dimensions in
                    -Self.origin(width: dimensions.width, height: dimensions.height, point: point, bounds: bounds).x
                }
                .alignmentGuide(.top) { [point, bounds] dimensions in
                    -Self.origin(width: dimensions.width, height: dimensions.height, point: point, bounds: bounds).y
                }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - Layout
    /// Where the label's top-leading corner goes for a label of the given size.
    nonisolated private static func origin(width: CGFloat, height: CGFloat, point: CGPoint, bounds: CGRect) -> CGPoint {
        let gap = dotSize / 2 + 3
        let top = point.y - gap - height
        if top >= bounds.minY {
            let leading = min(max(point.x + gap - width, bounds.minX), bounds.maxX - width)
            return CGPoint(x: leading, y: top)
        }
        let leading = max(point.x - gap - width, bounds.minX)
        return CGPoint(x: leading, y: point.y - height / 2)
    }
}
