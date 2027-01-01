//
//  ExerciseListSectionHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import SwiftUI

// MARK: - ExerciseListSectionHeaderView
/// The small uppercase label over a group of exercise rows: "RECENTLY TRAINED", "CHEST".
struct ExerciseListSectionHeaderView: View {

    // MARK: - Properties
    let title: String
    /// On the trailing side when it fits, else under the title.
    var subtitle: String?

    // MARK: - Body
    var body: some View {
        let titleText = Text(title)
            .appFont(.caption)
            .fontWeight(.semibold)
            .textCase(.uppercase)
            .tracking(0.7)

        Group {
            if let subtitle {
                let subtitleText = Text(subtitle).appFont(.caption)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        titleText
                        Spacer(minLength: 8)
                        subtitleText
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        titleText
                        subtitleText
                    }
                }
                .accessibilityElement(children: .combine)
            } else {
                titleText
            }
        }
        .foregroundStyle(.textSecondary)
        .accessibilityAddTraits(.isHeader)
    }
}
