//
//  CardHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - CardHeaderView
/// A title at the top of a card, with an optional caption on the trailing side, e.g.
/// "Estimated 1RM, kg · Last 12 weeks". At accessibility text sizes the caption goes under the
/// title. Unlike `SectionHeaderView` it adds no padding of its own.
struct CardHeaderView: View {

    // MARK: - Properties
    let title: String
    var subtitle: String?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))

        layout {
            Text(title)
                .appFont(.title2)
                .foregroundStyle(.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let subtitle {
                Text(subtitle)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 12) {
        CardHeaderView(title: "Estimated 1RM, kg", subtitle: "Last 12 weeks")
            .cardStyle()
        CardHeaderView(title: "Recent sessions")
            .cardStyle()
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
