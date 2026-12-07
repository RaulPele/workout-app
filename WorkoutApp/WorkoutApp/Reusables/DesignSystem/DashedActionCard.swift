//
//  DashedActionCard.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - DashedActionCard
/// A card-sized button with a dashed outline, used for "add" actions at the end of a stack.
struct DashedActionCard: View {

    // MARK: - Properties
    let title: String
    var systemImage: String = "plus"
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: CardStyle.cornerRadius, style: .continuous)

        Button(action: action) {
            Label(title, systemImage: systemImage)
                .appFont(.headline)
                .foregroundStyle(.textPrimary)
                .frame(maxWidth: .infinity, minHeight: 56)
                .padding(.horizontal)
                .background {
                    shape.strokeBorder(
                        Color.borderDashed,
                        style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])
                    )
                }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews
#Preview {
    DashedActionCard(title: "Add Exercises") {}
        .padding()
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
