//
//  StatsRangeSegmentView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - StatsRangeSegmentView
/// One option of the range control: its title, on a raised capsule when selected. The capsule
/// slides between options through the shared namespace.
struct StatsRangeSegmentView: View {

    // MARK: - Properties
    let range: StatsRange
    let isSelected: Bool
    let namespace: Namespace.ID
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            Text(range.title)
                .appFont(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(isSelected ? Color.textPrimary : Color.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(Color.border)
                            .matchedGeometryEffect(id: "selection", in: namespace)
                    }
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
