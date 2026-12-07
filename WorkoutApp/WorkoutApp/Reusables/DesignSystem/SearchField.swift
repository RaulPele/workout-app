//
//  SearchField.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - SearchField
/// A search box that sits in a screen's content, for screens that hide the navigation bar or
/// want the field below their own header. The border turns accent while editing, and a clear
/// button shows once there's text.
struct SearchField: View {

    // MARK: - Properties
    let prompt: String
    @Binding var text: String

    @FocusState private var isFocused: Bool

    // MARK: - Body
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)

        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.textSecondary)
                .accessibilityHidden(true)

            TextField(text: $text, prompt: Text(prompt).foregroundStyle(.textSecondary)) {
                Text(prompt)
            }
            .foregroundStyle(.textPrimary)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.search)
            .focused($isFocused)

            if !text.isEmpty {
                Button("Clear Search", systemImage: "xmark.circle.fill") {
                    text = ""
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(.textSecondary)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
                .buttonStyle(.plain)
                .transition(.opacity)
            }
        }
        .appFont(.body)
        .padding(.leading, 14)
        .padding(.trailing, text.isEmpty ? 14 : 2)
        .frame(minHeight: 48)
        .background {
            // Taps on the padding around the text focus the field too.
            shape
                .fill(Color.surface)
                .onTapGesture { isFocused = true }
        }
        .overlay {
            shape
                .strokeBorder(isFocused ? Color.accent : Color.border, lineWidth: isFocused ? 1.5 : 1)
                .allowsHitTesting(false)
        }
        .animation(.snappy, value: isFocused)
        .animation(.snappy, value: text.isEmpty)
    }
}

// MARK: - Previews
#Preview {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "Bench"

    VStack(spacing: 16) {
        SearchField(prompt: "Search exercises", text: $empty)
        SearchField(prompt: "Search exercises", text: $filled)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
