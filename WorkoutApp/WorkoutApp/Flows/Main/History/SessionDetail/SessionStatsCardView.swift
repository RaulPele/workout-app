//
//  SessionStatsCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - SessionStatsCardView
/// A session's totals in one card: three to a row, two at accessibility text sizes.
struct SessionStatsCardView: View {

    // MARK: - Properties
    let stats: [SessionStat]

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
                SessionStatView(stat: stat)
            }
        }
        .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        SessionStatsCardView(stats: SessionDetailViewModel(session: .mocked1).stats)
        SessionStatsCardView(stats: SessionDetailViewModel(session: .mockedWithoutHealthData).stats)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
