//
//  StatsRangePickerView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - StatsRangePickerView
/// Progress's range control: 4 weeks, 8 weeks, 6 months and 1 year in one segmented track.
/// At accessibility text sizes the options sit in two rows so their titles stay whole.
struct StatsRangePickerView: View {

    // MARK: - Properties
    @Binding var selection: StatsRange

    @Namespace private var namespace
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 2 : StatsRange.allCases.count
        let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: columnCount)
        let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)

        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(StatsRange.allCases) { range in
                StatsRangeSegmentView(range: range, isSelected: selection == range, namespace: namespace) {
                    withAnimation(.snappy) {
                        selection = range
                    }
                }
            }
        }
        .padding(3)
        .background(Color.surface, in: shape)
        .overlay {
            shape.strokeBorder(Color.border, lineWidth: 1)
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Time range")
    }
}

// MARK: - Previews
#Preview {
    @Previewable @State var selection = StatsRange.eightWeeks

    StatsRangePickerView(selection: $selection)
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
