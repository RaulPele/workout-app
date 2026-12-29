//
//  RowsCardSegment.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - RowsCardSegment
/// One row of a card that looks like `RowsCardView`, for lists of hundreds of rows. Each row draws its own
/// piece of the card, so the rows can sit straight in the screen's `LazyVStack` and nothing is as tall as the list.
struct RowsCardSegment: ViewModifier {

    // MARK: - Properties
    let isFirst: Bool
    let isLast: Bool

    // MARK: - Body
    func body(content: Content) -> some View {
        let radius = CardStyle.compactCornerRadius
        let topRadius = isFirst ? radius : 0
        let bottomRadius = isLast ? radius : 0

        VStack(spacing: 0) {
            content

            if !isLast {
                Rectangle()
                    .fill(Color.border)
                    .frame(height: 1)
                    .accessibilityHidden(true)
            }
        }
        .background(Color.surface)
        .overlay {
            // Taller than the row where the card goes on, so the clipping leaves only its sides.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Color.border, lineWidth: 1)
                .padding(.top, isFirst ? 0 : -2 * radius)
                .padding(.bottom, isLast ? 0 : -2 * radius)
                .allowsHitTesting(false)
        }
        .clipShape(UnevenRoundedRectangle(
            topLeadingRadius: topRadius,
            bottomLeadingRadius: bottomRadius,
            bottomTrailingRadius: bottomRadius,
            topTrailingRadius: topRadius,
            style: .continuous
        ))
    }
}

extension View {
    /// Draws this row's piece of a card of rows. See `RowsCardSegment`.
    func rowsCardSegment(isFirst: Bool, isLast: Bool) -> some View {
        modifier(RowsCardSegment(isFirst: isFirst, isLast: isLast))
    }
}

// MARK: - Previews
#Preview {
    let names = ["Barbell Curl", "Hammer Curls", "Preacher Curl"]

    LazyVStack(spacing: 0) {
        ForEach(names.enumerated(), id: \.element) { index, name in
            Text(name)
                .appFont(.headline)
                .foregroundStyle(.textPrimary)
                .frame(maxWidth: .infinity, minHeight: 60)
                .rowsCardSegment(isFirst: index == 0, isLast: index == names.count - 1)
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
