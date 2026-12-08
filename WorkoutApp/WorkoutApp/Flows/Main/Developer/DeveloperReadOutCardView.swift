//
//  DeveloperReadOutCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperReadOutCardView
/// The stats engine's numbers as label-over-value lines.
struct DeveloperReadOutCardView: View {

    // MARK: - Properties
    let items: [DeveloperReadOutItem]

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Stats engine")
                .appFont(.title2)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)

            if items.isEmpty {
                Text("Waiting for sessions to load…")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }

            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                    Text(item.value)
                        .appFont(.body)
                        .foregroundStyle(.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    DeveloperReadOutCardView(items: [
        DeveloperReadOutItem(title: "This week so far", value: "3 workouts · 2h 41m · 14,320 kg"),
        DeveloperReadOutItem(title: "Change vs last week", value: "+1 workouts · +19m · +6% volume")
    ])
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
#endif
