//
//  DeveloperProfileRow.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperProfileRow
/// The "Developer" row at the bottom of the Profile sheet. DEBUG builds only.
struct DeveloperProfileRow: View {

    // MARK: - Body
    var body: some View {
        NavigationLink {
            DeveloperScreen()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "hammer")
                    .foregroundStyle(.textAccent)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Developer")
                        .appFont(.headline)
                        .foregroundStyle(.textPrimary)
                    Text("Sample data and stats checks. Debug builds only.")
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .accessibilityHidden(true)
            }
            .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        DeveloperProfileRow()
            .padding(20)
            .frame(maxHeight: .infinity)
            .background(Color.appBackground)
    }
}
#endif
