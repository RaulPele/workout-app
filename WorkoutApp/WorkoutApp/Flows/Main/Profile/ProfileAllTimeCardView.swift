//
//  ProfileAllTimeCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ProfileAllTimeCardView
/// Profile's "All time" card: totals over every session on this iPhone.
struct ProfileAllTimeCardView: View {

    // MARK: - Properties
    let stats: [StatItem]

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("All time")
                .appFont(.title2)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)

            StatGridView(stats: stats, valueStyle: .title)
        }
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        ProfileAllTimeCardView(
            stats: [
                StatItem(label: "Workouts", value: "86"),
                StatItem(label: "Training time", value: "74h 12m"),
                StatItem(label: "Volume", value: "412 t")
            ]
        )
        ProfileAllTimeCardView(
            stats: [
                StatItem(label: "Workouts", value: nil),
                StatItem(label: "Training time", value: nil),
                StatItem(label: "Volume", value: nil)
            ]
        )
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
