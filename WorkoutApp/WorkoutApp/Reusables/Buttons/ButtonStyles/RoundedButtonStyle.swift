//
//  RoundedButtonStyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.04.2023.
//

import SwiftUI

// MARK: - ButtonStyles
struct ButtonStyles {

    // MARK: - Filled
    /// The Hearth primary button: a full-width capsule with an accent fill and dark ink text.
    /// Disabled, it turns into a `track` fill with `textDisabled` text.
    /// Pass other colors (and a border) for secondary actions, and a corner radius to sit among
    /// cards, e.g. Sign out on `surface` with the cards' compact radius.
    struct Filled: ButtonStyle {

        // MARK: - Properties
        var foregroundColor: Color = .textOnAccent
        var backgroundColor: Color = .accent
        var borderColor: Color?
        /// `nil` for a capsule, or the radius of a rounded rectangle.
        var cornerRadius: CGFloat?
        /// Higher for the one button a screen is about, such as Log set.
        var minHeight: CGFloat = 52

        @Environment(\.isEnabled) private var isEnabled

        // MARK: - Body
        @ViewBuilder
        func makeBody(configuration: Configuration) -> some View {
            if let cornerRadius {
                label(of: configuration, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            } else {
                label(of: configuration, in: Capsule())
            }
        }

        // MARK: - Private
        private func label(of configuration: Configuration, in shape: some InsettableShape) -> some View {
            configuration.label
                .appFont(.headline)
                .foregroundStyle(isEnabled ? foregroundColor : Color.textDisabled)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, minHeight: minHeight)
                .background(isEnabled ? backgroundColor : Color.track, in: shape)
                .overlay {
                    if let borderColor {
                        shape.strokeBorder(borderColor, lineWidth: 1)
                    }
                }
                .contentShape(shape)
                .opacity(configuration.isPressed ? 0.85 : 1)
                .scaleEffect(configuration.isPressed ? 0.98 : 1)
                .animation(.snappy(duration: 0.2), value: configuration.isPressed)
        }
    }
}

// MARK: - ButtonStyle Extension
extension ButtonStyle where Self == ButtonStyles.Filled {
    /// The Hearth primary button. See `ButtonStyles.Filled`.
    static var filled: ButtonStyles.Filled { ButtonStyles.Filled() }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 16) {
        Button("Add 3 Exercises") {}
            .buttonStyle(.filled)

        Button("Save") {}
            .buttonStyle(.filled)
            .disabled(true)

        Button("Sign out") {}
            .buttonStyle(
                ButtonStyles.Filled(
                    foregroundColor: .danger,
                    backgroundColor: .surface,
                    borderColor: .border,
                    cornerRadius: CardStyle.compactCornerRadius
                )
            )
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
