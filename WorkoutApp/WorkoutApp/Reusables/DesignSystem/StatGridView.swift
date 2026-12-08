//
//  StatGridView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - StatGridView
/// Totals in a grid, three to a row, two at accessibility text sizes. Place it in a card.
struct StatGridView: View {

    // MARK: - Properties
    let stats: [StatItem]
    var valueStyle: AppTextStyle = .headline

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: 8, alignment: .topLeading),
            count: dynamicTypeSize.isAccessibilitySize ? 2 : 3
        )
    }

    // MARK: - Body
    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
            ForEach(stats) { stat in
                StatItemView(stat: stat, valueStyle: valueStyle)
            }
        }
    }
}

// MARK: - Previews
#Preview {
    StatGridView(
        stats: [
            StatItem(label: "Workouts", value: "86"),
            StatItem(label: "Training time", value: "74h 12m"),
            StatItem(label: "Volume", value: "412 t"),
            StatItem(label: "Avg heart rate", value: nil)
        ],
        valueStyle: .title
    )
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
