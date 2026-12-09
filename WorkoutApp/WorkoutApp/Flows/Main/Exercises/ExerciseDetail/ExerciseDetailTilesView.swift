//
//  ExerciseDetailTilesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseDetailTilesView
/// Exercise detail's three numbers, each in its own tile, side by side and equally tall.
/// They stack at accessibility text sizes. A missing value shows a dash.
struct ExerciseDetailTilesView: View {

    // MARK: - Properties
    let stats: [StatItem]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let tilePadding = EdgeInsets(top: 14, leading: 12, bottom: 14, trailing: 12)

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 10))

        layout {
            ForEach(stats) { stat in
                StatItemView(stat: stat, valueStyle: .title)
                    .frame(maxHeight: .infinity, alignment: .topLeading)
                    .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: Self.tilePadding)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 20) {
        ExerciseDetailTilesView(stats: [
            StatItem(label: "Est. 1RM", value: "96 kg"),
            StatItem(label: "Best set", value: "82.5 × 5"),
            StatItem(label: "Sessions", value: "14")
        ])
        ExerciseDetailTilesView(stats: [
            StatItem(label: "Est. 1RM", value: nil),
            StatItem(label: "Best set", value: nil),
            StatItem(label: "Sessions", value: nil)
        ])
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
