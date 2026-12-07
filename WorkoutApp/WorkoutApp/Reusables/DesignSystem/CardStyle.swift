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

    var background: Color = .surface

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)

        content
            .padding()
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
    func cardStyle(background: Color = .surface) -> some View {
        modifier(CardStyle(background: background))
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

        Text("Tinted card")
            .appFont(.headline)
            .foregroundStyle(.textPrimary)
            .cardStyle(background: Color.accent.opacity(0.1))
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
