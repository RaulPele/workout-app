//
//  SetTargetView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - SetTargetView
/// What the current set asks for. The exercise's name is here rather than in the navigation title,
/// which cuts long names off.
struct SetTargetView: View {

    // MARK: - Properties
    let viewModel: ExerciseTrackingViewModel
    let size: SetTargetSize

    private var repsUnit: String {
        viewModel.targetReps == 1 ? "rep" : "reps"
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.exercise?.name ?? "")
                .appFont(size.nameStyle)
                .bold()
                .foregroundStyle(.accent)
                .accessibilityAddTraits(.isHeader)

            Text("Set \(viewModel.currentSet) of \(viewModel.totalSets)")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
                .accessibilityIdentifier(WatchAccessibilityID.ActiveSet.setCaption)

            if size.showsBar {
                SetProgressBar(currentSet: viewModel.currentSet, totalSets: viewModel.totalSets)
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(viewModel.targetReps, format: .number)
                    .appFont(size.repsStyle)
                    .foregroundStyle(.textPrimary)

                Text(repsUnit)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
            .lineLimit(1)
            .padding(.vertical, -4) // the number's line is much taller than its digits
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(viewModel.targetReps) \(repsUnit)")

            if size.showsLastTime, let lastTimeSet = viewModel.lastTimeSet {
                LastTimeSetView(lastTimeSet: lastTimeSet)
                    .appFont(size.lastTimeStyle)
            }
        }
    }
}
