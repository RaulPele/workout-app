//
//  PrimaryActionButtonStyle.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - PrimaryActionButtonStyle
/// The screen's main, safe action: the system's prominent capsule in accent with dark text, as wide
/// as the space it gets and at least 44 pt tall. Never use it for End or Discard.
struct PrimaryActionButtonStyle: PrimitiveButtonStyle {

    // MARK: - Body
    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role, action: configuration.trigger) {
            ActionButtonLabel(label: configuration.label)
                .foregroundStyle(.textOnAccent)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .tint(.accent)
    }
}

// MARK: - PrimitiveButtonStyle Extension
extension PrimitiveButtonStyle where Self == PrimaryActionButtonStyle {
    /// The screen's main action, in accent. See `PrimaryActionButtonStyle`.
    static var primaryAction: PrimaryActionButtonStyle { PrimaryActionButtonStyle() }
}

// MARK: - Previews
#Preview {
    VStack {
        Button("Log set", systemImage: "checkmark") {}
        Button("Save set") {}
            .disabled(true)
    }
    .buttonStyle(.primaryAction)
    .scenePadding(.horizontal)
}
