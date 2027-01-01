//
//  RestCountdownRingView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - RestCountdownRingView
/// The rest counting down inside a ring that empties with it, over how long it is in all.
struct RestCountdownRingView: View {

    // MARK: - Properties
    let remaining: TimeInterval
    let duration: TimeInterval
    var maxSize: CGFloat = 256
    /// Off when it's somewhere else on the screen.
    var showsDuration = true
    /// Makes the duration a button, for a rest that can be changed.
    var onDurationTapped: (() -> Void)?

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
                    .accessibilityLabel("Rest")
                    .accessibilityValue("\(remaining.spokenDuration) left of \(duration.spokenDuration)")
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.restCountdown)

                if showsDuration {
                    durationView
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .padding(.horizontal, lineWidth + 14)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: maxSize)
    }

    // MARK: - Private Views
    @ViewBuilder
    private var durationView: some View {
        if let onDurationTapped {
            RestTimeButton(title: "of \(duration.restFormatted)", duration: duration, onTap: onDurationTapped)
        } else {
            Text("of \(duration.restFormatted)")
                .appFont(.headline)
                .fontWeight(.regular)
                .monospacedDigit()
                .foregroundStyle(.textSecondary)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Previews
#Preview {
    RestCountdownRingView(remaining: 84, duration: 120)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
}

#Preview("Can be changed") {
    RestCountdownRingView(remaining: 72, duration: 90) {}
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
}
