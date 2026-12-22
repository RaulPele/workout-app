//
//  RestRingView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - RestRingView
/// The rest counting down inside a ring that empties with it. The ring takes the space it gets.
struct RestRingView: View {

    // MARK: - Properties
    let remaining: TimeInterval
    let duration: TimeInterval
    /// How much of the rest is over, from 0 to 1.
    let progress: Double

    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    private let minimumSize: CGFloat = 80
    private let lineWidth: CGFloat = 8

    private var countdownText: String {
        Duration.seconds(remaining.rounded(.down)).formatted(.time(pattern: .minuteSecond))
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            Circle()
                .inset(by: lineWidth / 2)
                .stroke(.track, lineWidth: lineWidth)

            Circle()
                .inset(by: lineWidth / 2)
                .trim(from: 0, to: 1 - progress)
                .stroke(.accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(isLuminanceReduced ? nil : .linear(duration: 1), value: progress)
                .dimmedInAlwaysOn()

            Text(countdownText)
                .appFont(.display)
                .foregroundStyle(.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, lineWidth + 6)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(minHeight: minimumSize, idealHeight: minimumSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rest")
        .accessibilityValue("\(remaining.spokenDuration) left of \(duration.spokenDuration)")
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier(WatchAccessibilityID.Rest.countdown)
    }
}

// MARK: - Previews
#Preview {
    RestRingView(remaining: 84, duration: 120, progress: 0.3)
}
