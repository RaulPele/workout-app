//
//  WatchStartView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import SwiftUI

// MARK: - WatchStartView
/// "Starting on your Apple Watch", and when that doesn't work, why, with a way to do the workout here.
struct WatchStartView: View {

    // MARK: - Properties
    let viewModel: WatchStartViewModel

    // MARK: - Body
    var body: some View {
        VStack(spacing: 14) {
            Button("Cancel", systemImage: "xmark", action: viewModel.handleCancelTapped)
                .buttonStyle(.icon(.secondary))
                .frame(maxWidth: .infinity, alignment: .leading)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)

            ScrollView {
                VStack(spacing: 24) {
                    if let problem = viewModel.problem {
                        WatchStartMessageView(
                            title: problem.title,
                            message: problem.message,
                            systemImage: "exclamationmark.triangle"
                        )
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.watchStartProblem)
                    } else {
                        WatchStartMessageView(
                            title: "Starting on your Apple Watch",
                            message: viewModel.message,
                            systemImage: "applewatch"
                        )
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.startingOnWatch)

                        ProgressView()
                            .controlSize(.large)
                            .tint(.accent)
                            .accessibilityHidden(true)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .defaultScrollAnchor(.center, for: .alignment)
            .scrollBounceBehavior(.basedOnSize)

            VStack(spacing: 10) {
                if viewModel.problem == nil {
                    Button("Cancel", action: viewModel.handleCancelTapped)
                        .buttonStyle(secondaryStyle)
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.cancelWatchStart)
                } else {
                    Button("Start on this iPhone", action: viewModel.handleStartHereTapped)
                        .buttonStyle(ButtonStyles.Filled(minHeight: 60))
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.startOnThisIPhone)
                    Button("Try again", action: viewModel.handleTryAgainTapped)
                        .buttonStyle(secondaryStyle)
                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.tryWatchAgain)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color.appBackground)
        .animation(.snappy, value: viewModel.problem)
        .sensoryFeedback(.warning, trigger: viewModel.problem) { _, problem in problem != nil }
        .onChange(of: viewModel.problem) { _, problem in
            if let problem {
                AccessibilityNotification.Announcement("\(problem.title). \(problem.message)").post()
            }
        }
    }

    // MARK: - Private Properties
    private var secondaryStyle: ButtonStyles.Filled {
        ButtonStyles.Filled(
            foregroundColor: .textPrimary,
            backgroundColor: .surface,
            borderColor: .border,
            minHeight: 60
        )
    }
}

// MARK: - Previews
private struct WatchStartPreview: View {
    @State private var viewModel: WatchStartViewModel

    init(refusalReason: WorkoutStartRefusal.Reason? = nil) {
        self._viewModel = State(wrappedValue: WatchStartViewModel(
            workout: SampleHistory.preview.templates[0],
            isFreestyle: false,
            starter: MockedWatchWorkoutStarter(isAvailable: true, refusalReason: refusalReason),
            onCancel: {},
            onStartHere: {}
        ))
    }

    var body: some View {
        WatchStartView(viewModel: viewModel)
            .task { viewModel.start() }
    }
}

#Preview("Starting, no answer after 15 s") {
    WatchStartPreview()
}

#Preview("Unfinished workout on the Watch") {
    WatchStartPreview(refusalReason: .unfinishedWorkout)
}
