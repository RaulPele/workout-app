//
//  WorkoutTemplatesListHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - WorkoutTemplatesListHeaderView
/// The Workouts tab's header, in place of a navigation bar: the title, a line about the Watch,
/// and the Account and New Workout buttons.
struct WorkoutTemplatesListHeaderView: View {

    // MARK: - Properties
    /// e.g. "All 4 sync to your Apple Watch". Hidden when `nil`.
    let subtitle: String?
    let onNewWorkout: () -> Void

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Workouts")
                    .appFont(.largeTitle)
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                if let subtitle {
                    HStack(spacing: 6) {
                        Image(systemName: "applewatch")
                            .accessibilityHidden(true)
                        Text(subtitle)
                    }
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                ProfileButton()
                    .buttonStyle(.icon(.secondary))

                Button("New Workout", systemImage: "plus", action: onNewWorkout)
                    .buttonStyle(.icon(.primary))
            }
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        WorkoutTemplatesListHeaderView(subtitle: "All 4 sync to your Apple Watch") {}
        WorkoutTemplatesListHeaderView(subtitle: nil) {}
    }
    .padding(.horizontal, 20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
