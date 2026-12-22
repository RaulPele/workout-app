//
//  SwapExerciseButton.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - SwapExerciseButton
/// The round button beside Log set. It opens the exercises that are still to come.
struct SwapExerciseButton: View {

    // MARK: - Properties
    /// The height of Log set.
    let size: CGFloat
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            Label("Swap exercise", systemImage: "arrow.left.arrow.right")
                .labelStyle(.iconOnly)
                .appFont(.headline)
                .foregroundStyle(.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.circle)
        .tint(.surface)
        .frame(width: size, height: size)
        .accessibilityIdentifier(WatchAccessibilityID.ActiveSet.swap)
    }
}

// MARK: - Previews
#Preview {
    SwapExerciseButton(size: 44) {}
}
