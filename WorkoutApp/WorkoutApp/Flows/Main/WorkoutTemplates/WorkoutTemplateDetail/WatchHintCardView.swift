//
//  WatchHintCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - WatchHintCardView
/// Tells you where to run a workout. This is where a phone "Start" button goes once logging comes to iPhone.
/// It says how to start the workout, not whether it has synced: the app doesn't know that.
struct WatchHintCardView: View {

    // MARK: - Properties
    let workoutName: String

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "applewatch")
                .appFont(.headline)
                .imageScale(.large)
                .foregroundStyle(.accent)
                .frame(width: 44, height: 44)
                .background(Color.accent.opacity(0.16), in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Start it on your Apple Watch")
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text("Open the app on your Watch and pick \(workoutName).")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle(padding: CardStyle.rowPadding)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews
#Preview {
    WatchHintCardView(workoutName: "Push Day")
        .padding(.horizontal, 16)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
