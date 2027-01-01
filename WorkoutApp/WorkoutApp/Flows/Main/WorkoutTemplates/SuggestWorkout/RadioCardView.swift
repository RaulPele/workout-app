//
//  RadioCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - RadioCardView
/// A card that's one of several to choose from, with room for more under its title.
struct RadioCardView<Content: View>: View {

    // MARK: - Properties
    let title: String
    let caption: String
    let isSelected: Bool
    let onSelect: () -> Void
    @ViewBuilder let content: Content

    @ScaledMetric(relativeTo: .body) private var radioSize: CGFloat = 26

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onSelect) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .appFont(.title2)
                            .foregroundStyle(.textPrimary)
                        Text(caption)
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Circle()
                        .strokeBorder(isSelected ? Color.accent : Color.borderDashed, lineWidth: isSelected ? radioSize * 0.3 : 2)
                        .frame(width: radioSize, height: radioSize)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isSelected ? .isSelected : [])

            content
        }
        .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: EdgeInsets())
        .overlay {
            RoundedRectangle(cornerRadius: CardStyle.compactCornerRadius, style: .continuous)
                .strokeBorder(Color.accent.opacity(isSelected ? 1 : 0), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .sensoryFeedback(.selection, trigger: isSelected) { $1 }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 10) {
        RadioCardView(title: "Full gym", caption: "Barbells, dumbbells, cables and machines", isSelected: true) {} content: {}
        RadioCardView(title: "No equipment", caption: "Body weight only", isSelected: false) {} content: {}
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
