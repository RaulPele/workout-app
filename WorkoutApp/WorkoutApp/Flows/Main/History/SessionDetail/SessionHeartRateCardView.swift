//
//  SessionHeartRateCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - SessionHeartRateCardView
/// "Heart rate, bpm" with the session's peak on the right ("Max 162"), over the chart.
struct SessionHeartRateCardView: View {

    // MARK: - Properties
    let chart: SessionHeartRateChart

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CardHeaderView(title: "Heart rate, bpm", subtitle: chart.maximumText)

            SessionHeartRateChartView(chart: chart)
        }
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    let session = WorkoutSession.mockedHistory.first { $0.averageHeartRate != nil } ?? .mocked1
    ScrollView {
        if let chart = SessionHeartRateChart(samples: SampleHeartRateCurve.samples(for: session), session: session) {
            SessionHeartRateCardView(chart: chart)
                .padding(20)
        }
    }
    .background(Color.appBackground)
}
