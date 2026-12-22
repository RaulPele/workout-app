//
//  WardrobeCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WardrobeCardView
/// What the dragon can wear, three to a row. At accessibility text sizes they're listed under each
/// other.
struct WardrobeCardView: View {

    // MARK: - Properties
    let stage: DragonStage
    let items: [WardrobeItem]
    let onTap: (WardrobeItem) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 8))

        VStack(alignment: .leading, spacing: 12) {
            CardHeaderView(title: "Wardrobe")

            layout {
                ForEach(items) { item in
                    WardrobeItemView(stage: stage, item: item) { onTap(item) }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
        .sensoryFeedback(.selection, trigger: items.filter(\.isWorn).map(\.id))
    }
}

// MARK: - Previews
#Preview {
    // Tuesday 22 December 2026.
    let now = Date(timeIntervalSince1970: 1_797_951_600)
    VStack(spacing: 14) {
        ForEach([1, 4, 52], id: \.self) { weeks in
            let stats = WorkoutStats(sessions: SampleHistory(weeks: weeks, now: now).sessions, now: now)
            let content = YourDragonContent(stats: stats, state: DragonState())
            WardrobeCardView(stage: content.dragon.stage, items: content.wardrobe) { _ in }
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
