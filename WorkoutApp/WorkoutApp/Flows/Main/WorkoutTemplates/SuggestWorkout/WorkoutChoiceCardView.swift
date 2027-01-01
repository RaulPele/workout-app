//
//  WorkoutChoiceCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - WorkoutChoiceCardView
/// A titled card around one choice.
struct WorkoutChoiceCardView<Content: View>: View {

    // MARK: - Properties
    let title: String
    /// On the trailing side of the title, e.g. "minutes".
    var unit: String?
    @ViewBuilder let content: Content

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CardHeaderView(title: title, subtitle: unit)
            content
        }
        .cardStyle(
            cornerRadius: CardStyle.compactCornerRadius,
            padding: EdgeInsets(top: 14, leading: 16, bottom: 16, trailing: 16)
        )
    }
}
