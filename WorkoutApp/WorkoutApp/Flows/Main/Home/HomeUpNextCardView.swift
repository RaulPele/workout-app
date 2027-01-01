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
    /// `nil` when there's none, which leaves only Freestyle.
    let workout: Workout?
    let onStart: () -> Void
    let onStartFreestyle: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        VStack(spacing: 0) {
            if let workout {
                upNext(workout)
                Rectangle()
                    .fill(Color.border)
                    .frame(height: 1)
                    .accessibilityHidden(true)
            }
            StartFreestyleRowView(onStart: onStartFreestyle)
        }
        .cardStyle(padding: EdgeInsets())
    }

    // MARK: - Private Views
    private func upNext(_ workout: Workout) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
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
        .padding(CardStyle.rowPadding)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        HomeUpNextCardView(workout: SampleHistory.preview.templates[0], onStart: {}, onStartFreestyle: {})
        HomeUpNextCardView(workout: nil, onStart: {}, onStartFreestyle: {})
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
