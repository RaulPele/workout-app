//
//  RowsCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - RowsCardView
/// One card holding a stack of rows, with a hairline between rows: the boards' grouped list.
/// Rows bring their own padding and a `surface` fill so they lift cleanly into context menus.
struct RowsCardView<Item: Identifiable, Row: View>: View {

    // MARK: - Properties
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    // MARK: - Body
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: CardStyle.compactCornerRadius, style: .continuous)

        LazyVStack(spacing: 0) {
            ForEach(items.enumerated(), id: \.element.id) { index, item in
                row(item)

                if index < items.count - 1 {
                    Rectangle()
                        .fill(Color.border)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
            }
        }
        .background(Color.surface, in: shape)
        .clipShape(shape)
        .overlay {
            shape
                .strokeBorder(Color.border, lineWidth: 1)
                .allowsHitTesting(false)
        }
    }
}
