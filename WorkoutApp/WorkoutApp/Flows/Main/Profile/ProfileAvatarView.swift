//
//  ProfileAvatarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ProfileAvatarView
/// The user's initials in a round badge, or a person symbol when there are none.
/// Decorative: the header next to it names the user.
struct ProfileAvatarView: View {

    // MARK: - Properties
    let initials: String?

    @ScaledMetric(relativeTo: .title2) private var size: CGFloat = 64

    // MARK: - Body
    var body: some View {
        Group {
            if let initials {
                Text(initials)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            } else {
                Image(systemName: "person.fill")
            }
        }
        .appFont(.stat)
        .foregroundStyle(.textPrimary)
        .frame(width: size, height: size)
        .background(Color.border, in: .circle)
        .accessibilityHidden(true)
    }
}

// MARK: - Previews
#Preview {
    HStack(spacing: 14) {
        ProfileAvatarView(initials: "RP")
        ProfileAvatarView(initials: "M")
        ProfileAvatarView(initials: nil)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.appBackground)
}
