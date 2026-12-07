//
//  IconButtonStyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - Icon
extension ButtonStyles {

    /// A round, icon-only button at least 44 pt across, for header actions and steppers.
    /// Give the button a title as well as an icon (`Button("New Workout", systemImage: "plus")`):
    /// the style shows only the icon, and VoiceOver reads the title.
    struct Icon: ButtonStyle {

        // MARK: - Prominence
        enum Prominence {
            /// Accent fill with dark ink, for the screen's main action.
            case primary
            /// `surface` fill with a hairline `border`, for other actions on the screen background.
            case secondary
            /// `surface` fill without a border, for buttons on a `surfaceRaised` box such as a stepper.
            case tonal
        }

        // MARK: - Properties
        var prominence: Prominence = .secondary

        @Environment(\.isEnabled) private var isEnabled

        // MARK: - Body
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .labelStyle(.iconOnly)
                .bold(prominence == .primary)
                .appFont(.headline)
                .imageScale(.large)
                .foregroundStyle(foregroundColor)
                .frame(minWidth: 44, minHeight: 44)
                .background(backgroundColor, in: .circle)
                .overlay {
                    if prominence == .secondary {
                        Circle().strokeBorder(Color.border, lineWidth: 1)
                    }
                }
                .contentShape(.circle)
                .opacity(configuration.isPressed ? 0.8 : 1)
                .scaleEffect(configuration.isPressed ? 0.94 : 1)
                .animation(.snappy(duration: 0.2), value: configuration.isPressed)
        }

        // MARK: - Private
        private var foregroundColor: Color {
            guard isEnabled else { return .textDisabled }
            return prominence == .primary ? .textOnAccent : .textPrimary
        }

        private var backgroundColor: Color {
            switch prominence {
            case .primary: isEnabled ? .accent : .track
            case .secondary, .tonal: .surface
            }
        }
    }
}

// MARK: - ButtonStyle Extension
extension ButtonStyle where Self == ButtonStyles.Icon {
    /// A round, icon-only button. See `ButtonStyles.Icon`.
    static func icon(_ prominence: ButtonStyles.Icon.Prominence) -> ButtonStyles.Icon {
        ButtonStyles.Icon(prominence: prominence)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        HStack(spacing: 8) {
            Button("Account", systemImage: "person") {}
                .buttonStyle(.icon(.secondary))
            Button("New Workout", systemImage: "plus") {}
                .buttonStyle(.icon(.primary))
            Button("New Workout", systemImage: "plus") {}
                .buttonStyle(.icon(.primary))
                .disabled(true)
        }

        HStack(spacing: 8) {
            Button("Decrease", systemImage: "minus") {}
                .buttonStyle(.icon(.tonal))
            Button("Increase", systemImage: "plus") {}
                .buttonStyle(.icon(.tonal))
                .disabled(true)
        }
        .padding(8)
        .background(Color.surfaceRaised, in: .rect(cornerRadius: 16))
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.appBackground)
}
