//
//  SuggestAnotherButton.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SuggestAnotherButton
/// Replaces a suggested workout with another one, for as long as there are others.
struct SuggestAnotherButton: View {

    // MARK: - Properties
    let isOutOfSuggestions: Bool
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            if isOutOfSuggestions {
                Text("No Other Suggestions")
            } else {
                Label {
                    Text("Suggest Another")
                } icon: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundStyle(.accent)
                }
            }
        }
        .buttonStyle(ButtonStyles.Filled(
            foregroundColor: .textPrimary,
            backgroundColor: .surface,
            borderColor: .border,
            minHeight: 48
        ))
        .disabled(isOutOfSuggestions)
    }
}
