//
//  PhoneRestView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneRestView
/// The rest between two sets: what was just logged, the countdown, and what's next.
struct PhoneRestView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel
    /// Not much height, as on a small iPhone.
    let isCompact: Bool

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    // MARK: - Body
    var body: some View {
        if verticalSizeClass == .compact {
            // A sideways iPhone has no height for the countdown under the rest.
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 14) {
                    justLogged
                    nextSet(alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                countdown(maxSize: 160)
                    .frame(maxWidth: .infinity)
            }
        } else {
            VStack(alignment: .leading, spacing: 14) {
                justLogged

                Spacer(minLength: 0)

                VStack(spacing: 22) {
                    countdown(maxSize: isCompact ? 212 : 256)
                    nextSet(alignment: .center)
                }
                .frame(maxWidth: .infinity)

                Spacer(minLength: 0)
            }
        }
    }

    // MARK: - Private Views
    private var justLogged: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.exercise?.name ?? viewModel.workoutName)
                .appFont(.largeTitle)
                .foregroundStyle(.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.exerciseName)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "checkmark")
                    .fontWeight(.bold)
                    .foregroundStyle(.success)
                    .accessibilityLabel("Logged")
                Text(viewModel.justLoggedText)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)
            }
            .appFont(.headline)
            .accessibilityElement(children: .combine)
        }
    }

    private func countdown(maxSize: CGFloat) -> some View {
        RestClockView(
            start: viewModel.restStart,
            isPaused: viewModel.isPaused,
            remaining: viewModel.restRemaining
        ) { remaining in
            RestCountdownRingView(remaining: remaining, duration: viewModel.restDuration, maxSize: maxSize)
        }
    }

    private func nextSet(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(viewModel.nextSetText)
                .appFont(.title)
                .foregroundStyle(.textPrimary)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.nextSet)

            if let lastTime = viewModel.lastTimeSet {
                Text("Last time \(lastTime.text)")
                    .appFont(.headline)
                    .fontWeight(.regular)
                    .foregroundStyle(.textSecondary)
                    .accessibilityLabel("Last time \(lastTime.spokenText)")
            }
        }
        .monospacedDigit()
        .multilineTextAlignment(alignment == .leading ? .leading : .center)
    }
}
