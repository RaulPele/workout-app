//
//  HomeHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeHeaderView
/// The Home tab's header, in place of a navigation bar: today's date over a greeting, and the
/// Account button.
struct HomeHeaderView: View {

    // MARK: - Properties
    /// "Thursday, 10 December".
    let dateLine: String
    /// "Good evening".
    let greeting: String

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(dateLine)
                    .appFont(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.textSecondary)

                Text(greeting)
                    .appFont(.largeTitle)
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            ProfileButton()
                .buttonStyle(.icon(.secondary))
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        HomeHeaderView(dateLine: "Thursday, 10 December", greeting: "Good evening")
        HomeHeaderView(dateLine: "Wednesday, 30 September", greeting: "Good afternoon")
    }
    .padding(.horizontal, 20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
