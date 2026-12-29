//
//  LogStepButton.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - LogStepButton
/// − or + beside a big number. Holding it down keeps going.
struct LogStepButton: View {

    // MARK: - Properties
    let title: String
    let systemImage: String
    let size: CGFloat
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            // The circle is part of the label: around the button, only the icon would take taps.
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .appFont(.title)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(isEnabled ? .textPrimary : .textDisabled)
                .frame(width: size, height: size)
                .background(Color.track, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
    }
}
