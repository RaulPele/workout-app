//
//  HeatBarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - HeatBarView
/// The heart heat as a bar: filled up to the heat, in the heat scale's colour there.
struct HeatBarView: View {

    // MARK: - Properties
    let heat: StreakHeat

    @ScaledMetric(relativeTo: .caption) private var height: CGFloat = 8

    // MARK: - Body
    var body: some View {
        Capsule()
            .fill(Color.track)
            .overlay {
                HeatBarFill(fraction: Double(heat.value) / 100)
                    .fill(heat.color)
            }
            .frame(height: min(height, 16))
            .animation(.snappy, value: heat)
            .accessibilityHidden(true)
    }
}

// MARK: - HeatBarFill
/// A capsule from the leading edge over `fraction` (0…1) of the width, at least a dot.
private struct HeatBarFill: Shape {
    var fraction: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let width = max(rect.height, rect.width * fraction)
        return Capsule().path(in: CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height))
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 16) {
        ForEach([1, 7, 12, 21, 30], id: \.self) { length in
            HeatBarView(heat: HomeStreakSummary.preview(length: length, lastWorkoutDaysAgo: 0).heat)
        }
        HeatBarView(heat: HomeStreakSummary.preview(length: 12, lastWorkoutDaysAgo: 5).heat)
    }
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
