//
//  TitleTextField.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - TitleTextField
/// A large, title-sized text field in a bordered box, with an optional inline message.
/// The border turns accent while editing and `danger` when the message is an error.
struct TitleTextField: View {

    // MARK: - Properties
    let placeholder: String
    @Binding var text: String
    var message: String?
    var isError = false
    var autofocus = false

    @FocusState private var isFocused: Bool

    // MARK: - Body
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)

        VStack(alignment: .leading, spacing: 6) {
            TextField(text: $text, prompt: Text(placeholder).foregroundStyle(.textSecondary)) {
                Text(placeholder)
            }
            .appFont(.title)
            .foregroundStyle(.textPrimary)
            .textInputAutocapitalization(.words)
            .submitLabel(.done)
            .focused($isFocused)
            .padding(.horizontal, 16)
            .frame(minHeight: 56)
            .background {
                // Taps on the padding around the text focus the field too.
                shape
                    .fill(Color.surface)
                    .onTapGesture { isFocused = true }
            }
            .overlay {
                shape
                    .strokeBorder(borderColor, lineWidth: isFocused || showsError ? 1.5 : 1)
                    .allowsHitTesting(false)
            }
            .animation(.snappy, value: isFocused)

            if let message {
                Text(message)
                    .appFont(.caption)
                    .foregroundStyle(isError ? Color.danger : Color.textSecondary)
                    .transition(.opacity)
            }
        }
        .animation(.snappy, value: message)
        .task {
            if autofocus {
                isFocused = true
            }
        }
    }

    // MARK: - Private
    private var showsError: Bool {
        isError && message != nil
    }

    private var borderColor: Color {
        if showsError { return .danger }
        return isFocused ? .accent : .border
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        TitleTextField(placeholder: "Workout name", text: .constant(""))
        TitleTextField(placeholder: "Workout name", text: .constant("Push Day"), message: "You already have a workout called Push Day.", isError: true)
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
