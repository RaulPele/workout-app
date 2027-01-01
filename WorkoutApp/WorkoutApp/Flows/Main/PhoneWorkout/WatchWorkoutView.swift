//
//  WatchWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import SwiftUI

// MARK: - WatchWorkoutView
/// The workout running on the Watch, full screen: the same steps as one on this iPhone, only to look at.
struct WatchWorkoutView: View {

    // MARK: - Properties
    @Bindable var viewModel: PhoneWorkoutViewModel

    /// Less height than this for the step, and the countdown gets smaller.
    private static let compactHeight: CGFloat = 480

    // MARK: - Body
    var body: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 14) {
                PhoneWorkoutHeaderView(viewModel: viewModel)

                if let lastUpdate = viewModel.lostSince {
                    WatchLostCardView(lastUpdate: lastUpdate)
                } else {
                    WorkoutSetsProgressView(
                        loggedSetCount: viewModel.loggedSetCount,
                        totalSetCount: viewModel.totalSetCount,
                        isOnWatch: true
                    )
                    WatchMetricsView(heartRate: viewModel.heartRate, activeEnergy: viewModel.activeEnergy)
                }
            }
            .padding(.horizontal, 20)

            GeometryReader { geometry in
                ScrollView {
                    step(isCompact: geometry.size.height < Self.compactHeight)
                        .opacity(viewModel.lostSince == nil ? 1 : 0.55)
                        .padding(.horizontal, 20)
                        .frame(minHeight: geometry.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            footer
                .padding(.horizontal, 20)
        }
        .padding(.vertical, 8)
        .background(Color.appBackground)
        .animation(.snappy, value: viewModel.currentStep)
        .animation(.snappy, value: viewModel.lostSince)
        .appBottomSheet(isPresented: $viewModel.isShowingExercises, detents: [.large]) {
            WorkoutExercisesView(viewModel: viewModel)
        }
    }

    // MARK: - Private Views
    @ViewBuilder
    private func step(isCompact: Bool) -> some View {
        if viewModel.isPaused {
            PhonePausedView(viewModel: viewModel)
                .transition(.opacity)
        } else if viewModel.isResting {
            PhoneRestView(viewModel: viewModel, isCompact: isCompact)
                .transition(.opacity)
        } else {
            WatchSetView(viewModel: viewModel)
                .transition(.opacity)
        }
    }

    @ViewBuilder
    private var footer: some View {
        if viewModel.lostSince != nil {
            Text("Reconnects by itself when your Watch is near.")
                .appFont(.body)
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
                .frame(minHeight: 44)
        } else {
            Button(viewModel.exercisesTitle, systemImage: "list.bullet", action: viewModel.handleExercisesTapped)
                .buttonStyle(WorkoutLinkButtonStyle())
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.exercises)
        }
    }
}

// MARK: - Previews
private struct WatchWorkoutPreview: View {
    @State private var viewModel: PhoneWorkoutViewModel

    init(
        connection: WatchConnection = .connected,
        isPaused: Bool = false,
        heartRate: Int? = 128,
        prepare: (inout WorkoutProgress) -> Void = { _ in }
    ) {
        let template = SampleHistory.preview.templates[0]
        var progress = WorkoutProgress(template: template, startDate: .now)
        prepare(&progress)
        self._viewModel = State(wrappedValue: PhoneWorkoutViewModel(
            workout: MockedLiveWorkout(
                progress: progress,
                isPaused: isPaused,
                heartRate: heartRate,
                activeEnergy: 46,
                watchConnection: connection
            ),
            template: template,
            statsService: MockedWorkoutStatsService(sessions: SampleHistory.preview.sessions),
            onMinimize: {}
        ))
    }

    var body: some View {
        WatchWorkoutView(viewModel: viewModel)
    }
}

#Preview("Set") {
    WatchWorkoutPreview { progress in
        _ = progress.logSet(reps: 6, weight: 77.5, at: .now)
        progress.finishRest(at: .now)
    }
}

#Preview("Rest, no heart rate") {
    WatchWorkoutPreview(heartRate: nil) { progress in
        _ = progress.logSet(reps: 6, weight: 80, at: .now)
    }
}

#Preview("Paused") {
    WatchWorkoutPreview(isPaused: true)
}

#Preview("Connection lost") {
    WatchWorkoutPreview(connection: .lost(lastUpdate: .now), heartRate: nil) { progress in
        _ = progress.logSet(reps: 6, weight: 77.5, at: .now)
        progress.finishRest(at: .now)
    }
}
