//
//  WorkoutSetsBar.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WorkoutSetsBar
/// How many of the whole workout's sets are logged: "1 of 18 sets" over a bar.
struct WorkoutSetsBar: View {

    // MARK: - Properties
    let loggedSetCount: Int
    let totalSetCount: Int

    private var fraction: Double {
        totalSetCount > 0 ? min(1, Double(loggedSetCount) / Double(totalSetCount)) : 0
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(loggedSetCount) of \(totalSetCount) sets")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            Capsule()
                .fill(.track)
                .frame(height: 4)
                .overlay {
                    Capsule()
                        .fill(.accent)
                        .visualEffect { [fraction] effect, geometry in
                            effect.offset(x: -geometry.size.width * (1 - fraction))
                        }
                }
                .clipShape(.capsule)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(loggedSetCount) of \(totalSetCount) sets logged")
    }
}
