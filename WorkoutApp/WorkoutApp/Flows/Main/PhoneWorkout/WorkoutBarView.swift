//
//  WorkoutBarView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutBarView
/// The running workout above the tabs, while it's minimised. A tap opens it again.
struct WorkoutBarView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel
    let onOpen: () -> Void

    @Environment(\.tabViewBottomAccessoryPlacement) private var placement

    private var content: WorkoutBarContent {
        viewModel.bar
    }

    /// Next to the tabs once they shrink, where there's little width.
    private var isInline: Bool {
        placement == .inline
    }

    // MARK: - Body
    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 12) {
                if !isInline {
                    Image(systemName: content.systemImage)
                        .appFont(.headline)
                        .foregroundStyle(content.isMuted ? .textSecondary : .accent)
                        .frame(width: 36, height: 36)
                        .background((content.isMuted ? Color.textSecondary : Color.accent).opacity(0.16), in: .circle)
                        .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 0) {
                    Text(content.title)
                        .appFont(.headline)
                        .foregroundStyle(.textPrimary)

                    if !isInline {
                        Text(content.subtitle)
                            .appFont(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                    }
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

                clock
                    .appFont(.stat)
                    .foregroundStyle(.textPrimary)
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.leading, isInline ? 16 : 6)
            .padding(.trailing, 18)
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        // The bar's height is the system's, and doesn't grow with the text.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the workout")
        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.bar)
    }

    // MARK: - Private Views
    @ViewBuilder
    private var clock: some View {
        switch content.clock {
        case .elapsedTime:
            WorkoutClockView(
                start: viewModel.clockStart,
                isPaused: viewModel.isClockStopped,
                elapsedTime: viewModel.elapsedTime
            )
        case .restCountdown:
            RestClockView(
                start: viewModel.restStart,
                isPaused: viewModel.isClockStopped,
                remaining: viewModel.restRemaining
            ) { remaining in
                Text(remaining.restFormatted)
                    .accessibilityLabel("\(remaining.spokenDuration) left")
            }
        case nil:
            EmptyView()
        }
    }
}
