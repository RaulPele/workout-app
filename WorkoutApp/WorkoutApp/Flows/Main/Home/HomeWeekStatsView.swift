//
//  HomeWeekStatsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeWeekStatsView
/// Workouts, Time and Volume side by side; two to a row at accessibility text sizes.
struct HomeWeekStatsView: View {

    // MARK: - Properties
    let stats: [HomeWeekStat]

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
                HomeWeekStatView(stat: stat)
            }
        }
    }
}
