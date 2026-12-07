//
//  MuscleFilterBarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - MuscleFilterBarView
/// A horizontally scrolling row of muscle filter chips with an "All" option.
/// It runs edge to edge: place it outside the screen's side padding, and it insets its chips to match.
struct MuscleFilterBarView: View {

    // MARK: - Properties
    let muscles: [MuscleGroup]
    @Binding var selection: MuscleGroup?

    // MARK: - Body
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ChipView(title: "All", isSelected: selection == nil, style: .filter, unselectedBackground: .surface) {
                    selection = nil
                }

                ForEach(muscles, id: \.self) { muscle in
                    ChipView(title: muscle.displayName, isSelected: selection == muscle, style: .filter, unselectedBackground: .surface) {
                        selection = selection == muscle ? nil : muscle
                    }
                }
            }
        }
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .scrollIndicators(.hidden)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Filter by muscle")
    }
}

// MARK: - Previews
#Preview {
    @Previewable @State var selection: MuscleGroup?

    MuscleFilterBarView(muscles: [.chest, .lats, .shoulders, .quadriceps, .hamstrings, .biceps], selection: $selection)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
