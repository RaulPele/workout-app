//
//  DeveloperStreakOptionsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperStreakOptionsView
/// "Streak" options: how long it is, with a chip per point on the heat scale, and how long ago its
/// latest workout was.
struct DeveloperStreakOptionsView: View {

    // MARK: - Properties
    @Bindable var viewModel: DeveloperViewModel

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FlowLayout {
                ForEach(StreakHeat.anchors, id: \.days) { anchor in
                    ChipView(
                        title: anchor.days == 1 ? "1 day" : "\(anchor.days) days",
                        isSelected: viewModel.streakLength == anchor.days
                    ) {
                        viewModel.streakLength = anchor.days
                    }
                }
            }

            StepperField(label: "Streak length, days", value: $viewModel.streakLength, range: 1...400)

            StepperField(
                label: "Last workout",
                value: $viewModel.streakLastWorkoutDaysAgo,
                range: 0...60,
                formatValue: DeveloperViewModel.daysAgoText
            )

            if viewModel.realSessionCount > 0 {
                Text("Your own sessions stay (\(viewModel.realSessionCount)), and can change the result.")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
#endif
