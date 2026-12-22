//
//  DragonGrowthCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - DragonGrowthCardView
/// "Growing up": the dragon's four stages, and how many workouts the next one takes. At
/// accessibility text sizes the stages are listed under each other.
struct DragonGrowthCardView: View {

    // MARK: - Properties
    let growth: DragonGrowth
    /// Around the stage he's at: his heart's colour.
    let ringColor: Color

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeaderView(title: "Growing up")

            if dynamicTypeSize.isAccessibilitySize {
                ForEach(growth.steps) { step in
                    DragonGrowthStepView(step: step, ringColor: ringColor, isRow: true)
                }
            } else {
                HStack(alignment: .top, spacing: 4) {
                    ForEach(growth.steps) { step in
                        DragonGrowthStepView(step: step, ringColor: ringColor)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ProgressBarView(fraction: growth.progress)

                Text(growth.progressText)
                    .appFont(.body)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .cardStyle()
    }
}

// MARK: - DragonGrowthStepView
/// One stage: him in a circle, or a lock while it's still to come.
private struct DragonGrowthStepView: View {
    let step: DragonGrowth.Step
    let ringColor: Color
    /// The circle beside the text instead of above it.
    var isRow = false

    var body: some View {
        let layout = isRow ? AnyLayout(HStackLayout(spacing: 14)) : AnyLayout(VStackLayout(spacing: 6))

        layout {
            DragonGrowthBadgeView(step: step, ringColor: ringColor)

            VStack(alignment: isRow ? .leading : .center, spacing: 1) {
                Text(step.stage.title)
                    .fontWeight(.semibold)
                    .foregroundStyle(.textPrimary)

                Text(step.caption)
                    .foregroundStyle(.textSecondary)
            }
            .appFont(.caption)
            .multilineTextAlignment(isRow ? .leading : .center)
        }
        .frame(maxWidth: .infinity, alignment: isRow ? .leading : .center)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - DragonGrowthBadgeView
private struct DragonGrowthBadgeView: View {
    let step: DragonGrowth.Step
    let ringColor: Color

    var body: some View {
        ZStack {
            if step.status == .locked {
                Image(systemName: "lock")
                    .font(.title3)
                    .foregroundStyle(.textSecondary)
            } else {
                DragonStillView(stage: step.stage, clothing: step.stage == .egg ? nil : .sweatband)
                    .padding(6)
            }
        }
        .frame(width: 64, height: 64)
        .background(Color.surfaceRaised, in: .circle)
        .overlay {
            Circle().strokeBorder(
                step.status == .current ? ringColor : Color.border,
                lineWidth: step.status == .current ? 2 : 1
            )
        }
        .overlay(alignment: .bottomTrailing) {
            if step.status == .past {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.textOnAccent)
                    .frame(width: 18, height: 18)
                    .background(Color.success, in: .circle)
                    .padding(2)
                    .background(Color.surface, in: .circle)
                    .offset(x: 2, y: 2)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Previews
#Preview {
    ScrollView {
        VStack(spacing: 14) {
            ForEach([0, 1, 86, 120, 260], id: \.self) { count in
                DragonGrowthCardView(growth: DragonGrowth(workoutCount: count), ringColor: .accent)
            }
        }
        .padding(20)
    }
    .background(Color.appBackground)
}
