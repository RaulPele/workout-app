//
//  SetTargetTilesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - SetTargetTilesView
/// "Target" and "Last time" side by side, or stacked at large text sizes. A new exercise only has a target.
struct SetTargetTilesView: View {

    // MARK: - Properties
    /// `nil` when nothing is planned.
    let target: String?
    let lastTime: LastTimeSet?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))

        layout {
            if let target {
                SetTargetTile(title: "Target", value: target, spokenValue: target)
            }

            if let lastTime {
                SetTargetTile(title: "Last time", value: lastTime.text, spokenValue: lastTime.spokenText)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - SetTargetTile
private struct SetTargetTile: View {
    let title: String
    let value: String
    let spokenValue: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            Text(value)
                .appFont(.stat)
                .foregroundStyle(.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .cardStyle(
            cornerRadius: CardStyle.compactCornerRadius,
            padding: EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(spokenValue)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        SetTargetTilesView(target: "6 reps", lastTime: LastTimeSet(reps: 6, weight: 82.5))
        SetTargetTilesView(target: "12 reps", lastTime: nil)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
