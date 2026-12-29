//
//  WorkoutLinkButtonStyle.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - WorkoutLinkButtonStyle
/// The text buttons under the workout's big button: Exercises, Next exercise, End workout.
struct WorkoutLinkButtonStyle: ButtonStyle {

    // MARK: - Properties
    var foregroundColor: Color = .textAccent

    // MARK: - Body
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .appFont(.headline)
            .lineLimit(1)
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}
