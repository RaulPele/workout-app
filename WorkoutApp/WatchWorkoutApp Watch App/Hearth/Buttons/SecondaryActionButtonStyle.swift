//
//  SecondaryActionButtonStyle.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - SecondaryActionButtonStyle
/// Every other action: the same capsule as `PrimaryActionButtonStyle`, filled with `surface`.
/// A button with the `.destructive` role gets `danger` text.
struct SecondaryActionButtonStyle: PrimitiveButtonStyle {

    // MARK: - Body
    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role, action: configuration.trigger) {
            ActionButtonLabel(label: configuration.label)
                .foregroundStyle(configuration.role == .destructive ? Color.danger : Color.textPrimary)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .tint(.surface)
    }
}

// MARK: - PrimitiveButtonStyle Extension
extension PrimitiveButtonStyle where Self == SecondaryActionButtonStyle {
    /// Any action but the screen's main one. See `SecondaryActionButtonStyle`.
    static var secondaryAction: SecondaryActionButtonStyle { SecondaryActionButtonStyle() }
}

// MARK: - Previews
#Preview {
    VStack {
        Button("Back") {}
        Button("Discard", role: .destructive) {}
    }
    .buttonStyle(.secondaryAction)
    .scenePadding(.horizontal)
}
