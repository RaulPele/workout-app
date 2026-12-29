//
//  ExerciseSwapMatchesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseSwapMatchesView
/// The card of good matches on Swap Exercise, with "See all" while some are left out.
struct ExerciseSwapMatchesView: View {

    // MARK: - Properties
    let matches: [ExerciseDefinition]
    let shownMatches: [ExerciseDefinition]
    let onSwap: (ExerciseDefinition) -> Void
    let onSeeAll: () -> Void

    // MARK: - Body
    var body: some View {
        let hidesMatches = shownMatches.count < matches.count

        LazyVStack(spacing: 0) {
            ForEach(shownMatches) { definition in
                Button {
                    onSwap(definition)
                } label: {
                    ExerciseRowView(definition: definition, accessory: .swap)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Swaps the exercise")
                .rowsCardSegment(
                    isFirst: definition.id == shownMatches.first?.id,
                    isLast: definition.id == shownMatches.last?.id && !hidesMatches
                )
            }

            if hidesMatches {
                ExerciseListSeeAllRowView(
                    count: matches.count,
                    spokenTitle: "See all \(matches.count) good matches",
                    systemImage: "chevron.down",
                    action: onSeeAll
                )
                .rowsCardSegment(isFirst: false, isLast: true)
            }
        }
    }
}
