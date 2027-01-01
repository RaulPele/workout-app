//
//  WatchLostCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import SwiftUI

// MARK: - WatchLostCardView
/// Says that what's shown about the Watch's workout is from before the connection was lost.
struct WatchLostCardView: View {

    // MARK: - Properties
    let lastUpdate: Date

    // MARK: - Body
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "applewatch.slash")
                .appFont(.headline)
                .foregroundStyle(.textSecondary)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Not connected to your Apple Watch")
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text("Last update \(lastUpdate, format: .dateTime.hour().minute()). The workout carries on there.")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle(
            cornerRadius: CardStyle.compactCornerRadius,
            padding: EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
        )
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.watchLost)
    }
}
