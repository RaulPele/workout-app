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
    /// Pass other colors (and a border) for secondary actions, e.g. Sign out on `surface`.
    struct Filled: ButtonStyle {

        // MARK: - Properties
        var foregroundColor: Color = .textOnAccent
        var backgroundColor: Color = .accent
        var borderColor: Color?

        @Environment(\.isEnabled) private var isEnabled

        // MARK: - Body
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .appFont(.headline)
                .foregroundStyle(isEnabled ? foregroundColor : Color.textDisabled)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(isEnabled ? backgroundColor : Color.track, in: .capsule)
                .overlay {
                    if let borderColor {
                        Capsule().strokeBorder(borderColor, lineWidth: 1)
                    }
                }
                .contentShape(.capsule)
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
            .buttonStyle(ButtonStyles.Filled(foregroundColor: .danger, backgroundColor: .surface, borderColor: .border))
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
