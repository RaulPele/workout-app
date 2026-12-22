//
//  ProgressInsightCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ProgressInsightCardView
/// The dragon with the fastest-improving lift for the range, which opens that exercise's detail. He
/// flexes about it each time the card appears. When no lift qualifies (3 sessions in the range and
/// a higher est. 1RM), a neutral line says what it takes.
struct ProgressInsightCardView: View {

    // MARK: - Properties
    let insight: ProgressInsight?
    let dragon: Dragon?
    let onOpen: () -> Void

    @State private var reaction: DragonReaction?

    // MARK: - Body
    var body: some View {
        if let insight {
            Button(action: onOpen) {
                ProgressInsightRowView(
                    title: insight.title,
                    subtitle: insight.subtitle,
                    dragon: dragon,
                    reaction: reaction,
                    showsChevron: true
                )
            }
            .buttonStyle(.plain)
            .onAppear {
                reaction = DragonReaction(move: .flex)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(insight.accessibilityLabel)
            .accessibilityHint("Opens the exercise's progress")
            .accessibilityAddTraits(.isButton)
        } else {
            ProgressInsightRowView(
                title: "No lift is trending up yet",
                subtitle: "Your fastest-improving lift shows here once a lift with 3 sessions in this range gets stronger.",
                dragon: dragon
            )
            .accessibilityElement(children: .combine)
        }
    }
}
