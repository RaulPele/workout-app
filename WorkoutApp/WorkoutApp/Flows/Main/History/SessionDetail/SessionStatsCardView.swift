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
    let stats: [StatItem]

    // MARK: - Body
    var body: some View {
        StatGridView(stats: stats)
            .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        SessionStatsCardView(stats: SessionDetailViewModel.preview(session: .mocked1).stats)
        SessionStatsCardView(stats: SessionDetailViewModel.preview(session: .mockedWithoutHealthData).stats)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
