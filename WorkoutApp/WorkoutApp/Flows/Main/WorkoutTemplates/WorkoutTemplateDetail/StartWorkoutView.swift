//
//  StartWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - StartWorkoutView
/// "Start Workout" at the bottom of Workout detail, and that the Watch runs it when there is one.
struct StartWorkoutView: View {

    // MARK: - Properties
    let runsOnWatch: Bool
    let onStart: () -> Void

    // MARK: - Body
    var body: some View {
        VStack(spacing: 10) {
            Button("Start Workout", action: onStart)
                .buttonStyle(ButtonStyles.Filled(minHeight: 56))
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.startOnDetail)

            if runsOnWatch {
                Label("Runs on your Apple Watch, with heart rate", systemImage: "applewatch")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        // Pinned to the bottom, so it can't take the whole screen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

// MARK: - Previews
#Preview {
    StartWorkoutView(runsOnWatch: true) {}
        .padding(.horizontal, 20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
