//
//  RoundedButton.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.04.2023.
//

import SwiftUI

// MARK: - Buttons
struct Buttons {

    // MARK: - Filled
    /// A `ButtonStyles.Filled` button with a loading state.
    struct Filled: View {

        // MARK: - Properties
        let title: String
        var backgroundColor: Color = .accent
        var foregroundColor: Color = .textOnAccent
        var borderColor: Color?
        var isLoading: Bool = false
        var onAction: () -> Void

        // MARK: - Body
        var body: some View {
            Button {
                onAction()
            } label: {
                Text(title)
                    .opacity(isLoading ? 0 : 1)
            }
            .buttonStyle(
                ButtonStyles.Filled(
                    foregroundColor: foregroundColor,
                    backgroundColor: backgroundColor,
                    borderColor: borderColor
                )
            )
            .disabled(isLoading)
            .overlay(loadingView, alignment: .center)
        }

        // MARK: - Private
        @ViewBuilder
        private var loadingView: some View {
            if isLoading {
                ActivityIndicator(color: foregroundColor)
            }
        }
    }
}

// MARK: - Previews
#Preview {
    VStack {
        Buttons.Filled(title: "Continue") {}

        Buttons.Filled(title: "Continue", isLoading: true) {}
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
