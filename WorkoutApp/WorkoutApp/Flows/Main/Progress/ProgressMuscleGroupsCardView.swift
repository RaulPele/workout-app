//
//  ProgressMuscleGroupsCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ProgressMuscleGroupsCardView
/// "Sets by muscle group": a horizontal bar per group for the range, most sets first, each against
/// the group with the most. All six groups are listed, so one left out shows as zero.
struct ProgressMuscleGroupsCardView: View {

    // MARK: - Properties
    let groups: [MuscleGroupSetCount]
    /// e.g. "Last 8 weeks".
    let subtitle: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var maxCount: Int {
        max(groups.map(\.setCount).max() ?? 0, 1)
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardHeaderView(title: "Sets by muscle group", subtitle: subtitle)

            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(groups) { group in
                        MuscleGroupStackedRowView(group: group, fraction: fraction(of: group))
                    }
                }
            } else {
                Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 10) {
                    ForEach(groups) { group in
                        MuscleGroupGridRowView(group: group, fraction: fraction(of: group))
                    }
                }
            }
        }
        .cardStyle()
    }

    // MARK: - Private Methods
    private func fraction(of group: MuscleGroupSetCount) -> Double {
        Double(group.setCount) / Double(maxCount)
    }
}

// MARK: - Previews
#Preview {
    ProgressMuscleGroupsCardView(
        groups: WorkoutStats(sessions: SampleHistory.preview.sessions).setsByMuscleGroup(for: .eightWeeks),
        subtitle: "Last 8 weeks"
    )
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
