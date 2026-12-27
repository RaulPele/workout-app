//
//  RestCountdownRingView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - RestCountdownRingView
/// The rest counting down inside a ring that empties with it.
struct RestCountdownRingView: View {

    // MARK: - Properties
    let remaining: TimeInterval
    let duration: TimeInterval
    var maxSize: CGFloat = 256

    private let lineWidth: CGFloat = 16

    private var fraction: Double {
        duration > 0 ? min(1, remaining / duration) : 0
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            Circle()
                .inset(by: lineWidth / 2)
                .stroke(Color.track, lineWidth: lineWidth)

            Circle()
                .inset(by: lineWidth / 2)
                .trim(from: 0, to: fraction)
                .stroke(Color.accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: fraction)

            VStack(spacing: 0) {
                Text(remaining.restFormatted)
                    .appFont(.countdown)
                    .foregroundStyle(.textPrimary)

                Text("of \(duration.restFormatted)")
                    .appFont(.headline)
                    .fontWeight(.regular)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .padding(.horizontal, lineWidth + 14)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: maxSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rest")
        .accessibilityValue("\(remaining.spokenDuration) left of \(duration.spokenDuration)")
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.restCountdown)
    }
}

// MARK: - Previews
#Preview {
    RestCountdownRingView(remaining: 84, duration: 120)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
}
