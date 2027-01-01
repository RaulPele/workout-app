//
//  ChipView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ChipView
/// A tappable capsule used for filters and multi/single-select pickers.
/// Selected chips fill with the accent; option chips also show a check.
struct ChipView: View {

    // MARK: - Style
    enum Style {
        /// An option in a multi- or single-select picker: shows a check when selected.
        case option
        /// A filter along the top of a list: no check, semibold, a little wider.
        case filter
        /// One of a few in a row that share its width: no check.
        case segment
    }

    // MARK: - Properties
    let title: String
    var isSelected: Bool = false
    var style: Style = .option
    /// The fill when not selected: `surface` on the screen background, `surfaceRaised` inside a card.
    var unselectedBackground: Color = .surfaceRaised
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if showsCheckmark {
                    Image(systemName: "checkmark")
                        .imageScale(.small)
                        .fontWeight(.bold)
                        .transition(.scale.combined(with: .opacity))
                }

                Text(title)
            }
            .appFont(.body)
            .fontWeight(isSelected || style == .filter ? .semibold : .medium)
            .foregroundStyle(isSelected ? Color.textOnAccent : Color.textPrimary)
            .multilineTextAlignment(.leading)
            .padding(.leading, showsCheckmark ? 10 : horizontalPadding)
            .padding(.trailing, horizontalPadding)
            .frame(maxWidth: style == .segment ? .infinity : nil, minHeight: 44)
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

    // MARK: - Private
    private var showsCheckmark: Bool {
        isSelected && style == .option
    }

    private var horizontalPadding: CGFloat {
        switch style {
        case .option: 14
        case .filter: 16
        case .segment: 4
        }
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
            ChipView(title: "All", isSelected: true, style: .filter, unselectedBackground: .surface) {}
            ChipView(title: "Lats", style: .filter, unselectedBackground: .surface) {}
        }
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
