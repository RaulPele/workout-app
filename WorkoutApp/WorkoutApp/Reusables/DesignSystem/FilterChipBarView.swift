//
//  FilterChipBarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - FilterChipBarView
/// A horizontally scrolling row of filter chips, led by an "All" chip that clears the filter.
/// Tapping the selected chip clears it too. It runs edge to edge: place it outside the screen's
/// side padding, and it insets its chips to match.
struct FilterChipBarView<Option: Hashable>: View {

    // MARK: - Properties
    /// The chip that clears the filter, e.g. "All" or "All workouts".
    let allTitle: String
    let options: [Option]
    let title: (Option) -> String
    @Binding var selection: Option?
    /// What VoiceOver calls the bar, e.g. "Filter by muscle".
    let accessibilityLabel: String

    // MARK: - Body
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ChipView(title: allTitle, isSelected: selection == nil, style: .filter, unselectedBackground: .surface) {
                        selection = nil
                    }

                    ForEach(options, id: \.self) { option in
                        ChipView(title: title(option), isSelected: selection == option, style: .filter, unselectedBackground: .surface) {
                            selection = selection == option ? nil : option
                        }
                    }
                }
            }
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .scrollIndicators(.hidden)
            // The filter can also be picked elsewhere, such as from "See all".
            .onChange(of: selection) { _, selection in
                guard let selection else { return }
                withAnimation(.snappy) {
                    proxy.scrollTo(selection)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }
}

// MARK: - Previews
#Preview {
    @Previewable @State var selection: String?

    FilterChipBarView(
        allTitle: "All workouts",
        options: ["Push Day", "Pull Day", "Leg Day", "Full Body"],
        title: { $0 },
        selection: $selection,
        accessibilityLabel: "Filter by workout"
    )
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
