//
//  StartFreestyleHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - StartFreestyleHeaderView
/// Starts a freestyle workout, in the card above the workouts on the Workouts tab.
struct StartFreestyleHeaderView: View {

    // MARK: - Properties
    let onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text("Freestyle")
                    .appFont(.title)
                    .foregroundStyle(.textPrimary)
                Text("Nothing planned. Add exercises as you go.")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            Button("Start", action: onStart)
                .buttonStyle(.filled)
                .fixedSize()
                .accessibilityLabel("Start Freestyle")
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.startFreestyleOnWorkouts)
        }
        .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 12))
    }
}

#Preview {
    StartFreestyleHeaderView {}
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
