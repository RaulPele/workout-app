//
//  MuscleGroupBarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - MuscleGroupBarView
/// A horizontal accent bar, rounded at its end, filling `fraction` of the width it's given.
/// Nothing shows for zero.
struct MuscleGroupBarView: View {

    // MARK: - Properties
    /// 0…1, against the group with the most sets.
    let fraction: Double

    @ScaledMetric(relativeTo: .caption) private var height: CGFloat = 12

    // MARK: - Body
    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: min(height, 24))
            .overlay(alignment: .leading) {
                GeometryReader { geometry in
                    UnevenRoundedRectangle(bottomTrailingRadius: 4, topTrailingRadius: 4, style: .continuous)
                        .fill(Color.accent)
                        .frame(width: fraction > 0 ? max(4, geometry.size.width * fraction) : 0)
                }
            }
            .animation(.snappy, value: fraction)
            .accessibilityHidden(true)
    }
}
