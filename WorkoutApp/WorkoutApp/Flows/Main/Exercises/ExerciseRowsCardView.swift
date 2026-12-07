//
//  ExerciseRowsCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ExerciseRowsCardView
/// One card holding a stack of exercise rows, with a hairline between rows.
struct ExerciseRowsCardView<Row: View>: View {

    // MARK: - Properties
    let definitions: [ExerciseDefinition]
    @ViewBuilder let row: (ExerciseDefinition) -> Row

    // MARK: - Body
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: CardStyle.compactCornerRadius, style: .continuous)

        LazyVStack(spacing: 0) {
            ForEach(definitions.enumerated(), id: \.element.id) { index, definition in
                row(definition)

                if index < definitions.count - 1 {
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
