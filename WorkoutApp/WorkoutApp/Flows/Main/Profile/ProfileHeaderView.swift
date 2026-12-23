//
//  ProfileHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ProfileHeaderView
/// The top of Profile: the avatar beside the user's name and how they signed in, if they did.
/// At accessibility text sizes the name moves under the avatar so it has the full width.
struct ProfileHeaderView: View {

    // MARK: - Properties
    let header: ProfileHeader

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
            : AnyLayout(HStackLayout(spacing: 14))
    }

    // MARK: - Body
    var body: some View {
        layout {
            ProfileAvatarView(initials: header.initials)

            VStack(alignment: .leading, spacing: 2) {
                Text(header.title)
                    .appFont(header.isTitleEmail ? .title : .largeTitle)
                    .foregroundStyle(.textPrimary)
                    .lineLimit(header.isTitleEmail ? 1 : 2)
                    .minimumScaleFactor(0.6)
                    .truncationMode(.middle)
                    .accessibilityAddTraits(.isHeader)

                Text(header.subtitle)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews
#Preview {
    VStack(alignment: .leading, spacing: 32) {
        ProfileHeaderView(header: ProfileHeader(user: AuthUser(uid: "1", email: "raul@example.com", displayName: "Raul Pele")))
        ProfileHeaderView(header: ProfileHeader(user: AuthUser(uid: "2", email: "raul.pele2001@example.com", displayName: nil)))
        ProfileHeaderView(header: ProfileHeader(user: nil))
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
