//
//  WorkoutCapsuleButtonStyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutCapsuleButtonStyle
/// A small capsule button, as wide as its title: End in the header, "Do now" in the exercise list.
struct WorkoutCapsuleButtonStyle: ButtonStyle {

    // MARK: - Properties
    var foregroundColor: Color = .textPrimary
    var backgroundColor: Color = .surfaceRaised
    var borderColor: Color = .clear

    @Environment(\.isEnabled) private var isEnabled

    // MARK: - Body
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .appFont(.headline)
            .lineLimit(1)
            .foregroundStyle(isEnabled ? foregroundColor : .textDisabled)
            .padding(.horizontal, 18)
            .frame(minHeight: 44)
            .background(backgroundColor, in: .capsule)
            .overlay {
                Capsule().strokeBorder(borderColor, lineWidth: 1)
            }
            .contentShape(.capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Previews
#Preview {
    HStack {
        Button("End") {}
            .buttonStyle(WorkoutCapsuleButtonStyle(foregroundColor: .danger, backgroundColor: .surface, borderColor: .border))
        Button("Do now") {}
            .buttonStyle(WorkoutCapsuleButtonStyle())
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.appBackground)
}
