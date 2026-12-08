//
//  DeveloperActionCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperActionCardView
/// A developer tool: a title, what it does, optional controls, and the button that runs it.
struct DeveloperActionCardView<Content: View>: View {

    // MARK: - Properties
    let title: String
    let message: String
    let buttonTitle: String
    var isDisabled = false
    let action: () async -> Void
    @ViewBuilder var content: Content

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .appFont(.title2)
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text(message)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            content

            Button(buttonTitle) {
                Task { await action() }
            }
            .buttonStyle(ButtonStyles.Filled(cornerRadius: CardStyle.compactCornerRadius))
            .disabled(isDisabled)
        }
        .cardStyle()
    }
}

// MARK: - Initializers
extension DeveloperActionCardView where Content == EmptyView {
    init(title: String, message: String, buttonTitle: String, isDisabled: Bool = false, action: @escaping () async -> Void) {
        self.init(title: title, message: message, buttonTitle: buttonTitle, isDisabled: isDisabled, action: action) {
            EmptyView()
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        DeveloperActionCardView(
            title: "Sample workouts",
            message: "Push, Pull and Leg Day from catalog exercises.",
            buttonTitle: "Add sample workouts"
        ) {}

        DeveloperActionCardView(
            title: "Sample history",
            message: "Replaces earlier sample sessions.",
            buttonTitle: "Add 1 year",
            isDisabled: true
        ) {} content: {
            Text("Controls")
                .appFont(.body)
                .foregroundStyle(.textPrimary)
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
#endif
