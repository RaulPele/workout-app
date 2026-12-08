//
//  DeveloperStatusView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperStatusView
/// The last tool's result, pinned to the bottom so it shows wherever the screen is scrolled.
struct DeveloperStatusView: View {

    // MARK: - Properties
    let message: String?
    let isWorking: Bool

    // MARK: - Body
    var body: some View {
        HStack(spacing: 10) {
            if isWorking {
                ProgressView()
                    .tint(.textPrimary)
            }

            Text(isWorking ? "Working…" : message ?? "")
                .appFont(.body)
                .foregroundStyle(.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle(background: .surfaceRaised, cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 8)
        .bottomFadeBackground()
        .accessibilityAddTraits(.updatesFrequently)
    }
}

// MARK: - Previews
#Preview {
    VStack {
        DeveloperStatusView(message: "Added 162 sessions over 1 year from Push Day, Pull Day and Leg Day.", isWorking: false)
        DeveloperStatusView(message: nil, isWorking: true)
    }
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
#endif
