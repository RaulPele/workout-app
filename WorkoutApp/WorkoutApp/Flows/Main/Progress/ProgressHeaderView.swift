//
//  ProgressHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ProgressHeaderView
/// The Progress tab's header, in place of a navigation bar: the title and the "All sessions"
/// link. At accessibility text sizes the link goes under the title.
struct ProgressHeaderView: View {

    // MARK: - Properties
    let onAllSessions: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))

        layout {
            Text("Progress")
                .appFont(.largeTitle)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onAllSessions) {
                Text("All sessions")
                    .appFont(.body)
                    .fontWeight(.semibold)
                    .foregroundStyle(.textPrimary)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Lists every session, week by week")
        }
    }
}

// MARK: - Previews
#Preview {
    ProgressHeaderView {}
        .padding(.horizontal, 20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
