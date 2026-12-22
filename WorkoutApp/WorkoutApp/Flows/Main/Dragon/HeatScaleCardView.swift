//
//  HeatScaleCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - HeatScaleCardView
/// The heat scale from embers to blue, with where the dragon is on it and what moves him.
struct HeatScaleCardView: View {

    // MARK: - Properties
    let heat: StreakHeat

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardHeaderView(title: "Heat", subtitle: "\(heat.value) of 100")

            VStack(spacing: 6) {
                HeatScaleView(heat: heat)
                HeatScaleLabelsView()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Heat scale from embers to blue")
            .accessibilityValue("\(heat.value) of 100, \(heat.band.title.lowercased())")

            Text("Each workout stokes the flame. Skip a few days and it cools back to embers. At 85 it burns white\u{2011}hot, at 100 blue.")
                .appFont(.body)
                .foregroundStyle(.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }
}

// MARK: - HeatScaleView
/// The scale's colours on a bar, with a knob at the heat.
private struct HeatScaleView: View {
    let heat: StreakHeat

    private let knobSize: CGFloat = 18

    var body: some View {
        Capsule()
            .fill(LinearGradient(gradient: StreakHeat.gradient, startPoint: .leading, endPoint: .trailing))
            .frame(height: 10)
            .frame(height: knobSize)
            .overlay {
                Circle()
                    .fill(Color.textPrimary)
                    .strokeBorder(Color.surface, lineWidth: 3)
                    .frame(width: knobSize, height: knobSize)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .visualEffect { [fraction = Double(heat.value) / 100, knobSize] effect, geometry in
                        effect.offset(x: (geometry.size.width - knobSize) * fraction)
                    }
                    .animation(.snappy, value: heat)
            }
    }
}

// MARK: - HeatScaleLabelsView
/// "Embers", "Warm", "Gold" and "Blue" under their places on the scale; just the two ends when
/// the text is too large for all four.
private struct HeatScaleLabelsView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack {
            Text(HeatBand.embers.title)
            Spacer()
            Text(HeatBand.blue.title)
        }
        .overlay {
            if !dynamicTypeSize.isAccessibilitySize {
                HeatScaleMiddleLabelsLayout {
                    Text(HeatBand.warm.title)
                    Text(HeatBand.gold.title)
                }
            }
        }
        .appFont(.caption)
        .foregroundStyle(.textSecondary)
    }
}

// MARK: - HeatScaleMiddleLabelsLayout
/// Centres two labels on 33% and 66% of the width, where the warm and gold poses are.
private struct HeatScaleMiddleLabelsLayout: Layout {
    private let positions: [Double] = [0.33, 0.66]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, position) in zip(subviews, positions) {
            subview.place(
                at: CGPoint(x: bounds.minX + bounds.width * position, y: bounds.midY),
                anchor: .center,
                proposal: .unspecified
            )
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        ForEach([8, 66, 100], id: \.self) { heat in
            HeatScaleCardView(heat: StreakHeat(value: heat))
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
