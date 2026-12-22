//
//  WorkoutsLoadingView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - WorkoutsLoadingView
/// Shown while the Watch waits for the workouts from the iPhone.
struct WorkoutsLoadingView: View {

    // MARK: - Body
    var body: some View {
        VStack {
            // The Watch's spinner fills the space it gets, which would push the text away.
            ActivityIndicator(color: .accent)
                .fixedSize()

            Text("Loading workouts")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .scenePadding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading workouts")
        .accessibilityIdentifier(WatchAccessibilityID.Workouts.loading)
    }
}

// MARK: - Previews
#Preview {
    WorkoutsLoadingView()
}
