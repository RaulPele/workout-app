//
//  ChipView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ChipView
/// A tappable capsule used for filters and multi/single-select pickers.
/// Selected chips fill with the accent and show a check.
struct ChipView: View {

    // MARK: - Properties
    let title: String
    var isSelected: Bool = false
    /// The fill when not selected: `surface` on the screen background, `surfaceRaised` inside a card.
    var unselectedBackground: Color = .surfaceRaised
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .imageScale(.small)
                        .fontWeight(.bold)
                        .transition(.scale.combined(with: .opacity))
                }

                Text(title)
            }
            .appFont(.body)
            .fontWeight(isSelected ? .semibold : .medium)
            .foregroundStyle(isSelected ? Color.textOnAccent : Color.textPrimary)
            .padding(.leading, isSelected ? 10 : 14)
            .padding(.trailing, 14)
            .frame(minHeight: 44)
            .background(isSelected ? Color.accent : unselectedBackground, in: .capsule)
            .overlay {
                Capsule()
                    .strokeBorder(isSelected ? Color.accent : Color.border, lineWidth: 1)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 16) {
        FlowLayout {
            ChipView(title: "Chest", isSelected: true) {}
            ChipView(title: "Triceps") {}
            ChipView(title: "Shoulders") {}
        }
        .cardStyle()

        FlowLayout {
            ChipView(title: "All", isSelected: true, unselectedBackground: .surface) {}
            ChipView(title: "Lats", unselectedBackground: .surface) {}
        }
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
