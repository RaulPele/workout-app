//
//  PRBadgeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - PRBadgeView
/// A small accent "PR" tag next to a personal-record set or session. VoiceOver reads it as
/// "Personal record".
struct PRBadgeView: View {

    // MARK: - Body
    var body: some View {
        Text("PR")
            .appFont(.caption)
            .bold()
            .foregroundStyle(.textOnAccent)
            .padding(.horizontal, 6)
            .background(Color.accent, in: .rect(cornerRadius: 5, style: .continuous))
            .accessibilityLabel("Personal record")
    }
}

// MARK: - Previews
#Preview {
    HStack(spacing: 6) {
        Text("82.5 kg × 5")
            .appFont(.body)
            .foregroundStyle(.textPrimary)
        PRBadgeView()
    }
    .cardStyle()
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
