//
//  HomeUpNextCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - HomeUpNextCardView
/// "Up next": the workout done longest ago, ready to start.
struct HomeUpNextCardView: View {

    // MARK: - Properties
    let workout: Workout
    let onStart: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text("Up next")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)

                Text(workout.name)
                    .appFont(.title)
                    .foregroundStyle(.textPrimary)

                Text(workout.countsSummary)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            Button("Start", action: onStart)
                .buttonStyle(.filled)
                .fixedSize()
                .accessibilityLabel("Start \(workout.name)")
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.startOnHome)
        }
        .cardStyle(padding: CardStyle.rowPadding)
    }
}

// MARK: - Previews
#Preview {
    HomeUpNextCardView(workout: SampleHistory.preview.templates[0]) {}
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
