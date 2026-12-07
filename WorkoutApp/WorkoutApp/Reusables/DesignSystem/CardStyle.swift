//
//  CardStyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - CardStyle
/// The single card surface used across the app: padded content on a rounded `surface` fill
/// with a 1 pt `border` outline.
struct CardStyle: ViewModifier {
    static let cornerRadius: CGFloat = 24
    /// For exercise cards inside a workout, which sit in tighter stacks.
    static let compactCornerRadius: CGFloat = 20
    static let padding = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
    /// Shorter top and bottom padding, for cards in a list such as workouts and exercises.
    static let rowPadding = EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16)

    var background: Color = .surface
    var cornerRadius: CGFloat = CardStyle.cornerRadius
    var padding: EdgeInsets = CardStyle.padding

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background, in: shape)
            .overlay {
                shape.strokeBorder(Color.border, lineWidth: 1)
            }
            .contentShape(shape)
            .contentShape(.contextMenuPreview, shape)
    }
}

// MARK: - View Extension
extension View {
    func cardStyle(
        background: Color = .surface,
        cornerRadius: CGFloat = CardStyle.cornerRadius,
        padding: EdgeInsets = CardStyle.padding
    ) -> some View {
        modifier(CardStyle(background: background, cornerRadius: cornerRadius, padding: padding))
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 12) {
        VStack(alignment: .leading, spacing: 4) {
            Text("Push Day")
                .appFont(.title)
                .foregroundStyle(.textPrimary)
            Text("6 exercises · 18 sets")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
        }
        .cardStyle()

        Text("Row card")
            .appFont(.headline)
            .foregroundStyle(.textPrimary)
            .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)

        Text("Tinted card")
            .appFont(.headline)
            .foregroundStyle(.textPrimary)
            .cardStyle(background: Color.accent.opacity(0.1))
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
