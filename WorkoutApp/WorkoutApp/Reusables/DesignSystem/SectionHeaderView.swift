//
//  SectionHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - SectionHeaderView
/// A section title for scrolling card layouts, with an optional subtitle.
/// The subtitle sits on the trailing side when it fits and wraps below the title when it doesn't.
struct SectionHeaderView: View {

    // MARK: - Properties
    let title: String
    var subtitle: String?

    // MARK: - Body
    var body: some View {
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
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Private
    private var titleText: some View {
        Text(title)
            .appFont(.title2)
            .foregroundStyle(.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var subtitleText: some View {
        if let subtitle {
            Text(subtitle)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
        }
    }
}

// MARK: - Previews
#Preview {
    VStack {
        SectionHeaderView(title: "Exercises", subtitle: "6 exercises · 18 sets")
        SectionHeaderView(title: "This week")
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
