//
//  WorkoutCompleteView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WorkoutCompleteView
/// Full screen, after a workout is finished on the Watch or on this iPhone: the dragon's reaction, the workout in
/// numbers, and what it did for the streak, the records and the achievements.
struct WorkoutCompleteView: View {

    // MARK: - Properties
    let viewModel: WorkoutCompleteViewModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var hasAppeared = false

    private static let dragonSize: CGFloat = 215

    // MARK: - Body
    var body: some View {
        @Bindable var viewModel = viewModel
        let content = viewModel.content

        ScrollView {
            VStack(spacing: 14) {
                DragonView(
                    dragon: content.dragon,
                    size: Self.dragonSize,
                    reaction: viewModel.reaction,
                    previousStage: content.previousStage
                )
                .frame(maxWidth: .infinity)
                .background {
                    DragonGlowView(heat: content.dragon.heat)
                        .padding(-40)
                }

                WorkoutCompleteHeaderView(content: content)
                    .padding(.bottom, 4)

                WorkoutCompleteStatsView(stats: content.stats)

                if let streak = content.streak {
                    WorkoutCompleteStreakCardView(streak: streak)
                }

                if let saveAsWorkout = viewModel.saveAsWorkout {
                    switch saveAsWorkout.state {
                    case .unsaved:
                        SaveAsWorkoutCardView(message: saveAsWorkout.message, onSave: viewModel.handleSaveAsWorkoutTapped)
                    case .saved(let name):
                        WorkoutSavedCardView(name: name)
                    case nil:
                        EmptyView()
                    }
                }

                ForEach(content.achievements) { item in
                    WorkoutCompleteAchievementCardView(item: item)
                }

                if !content.newBests.isEmpty {
                    WorkoutCompleteNewBestCardView(newBests: content.newBests)
                }
            }
            .padding(.horizontal, 20)
            // Room for him to fly without disappearing behind the Dynamic Island.
            .padding(.top, 44)
            .padding(.bottom, 8)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 4) {
                WorkoutCompleteButtonsView(
                    showsShare: content.shareCard != nil,
                    onDone: viewModel.handleDoneTapped,
                    onShare: viewModel.handleShareTapped
                )

                Button(action: viewModel.handleSessionTapped) {
                    Text("See the full session")
                        .appFont(.headline)
                        .foregroundStyle(.textAccent)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
            .bottomFadeBackground()
        }
        .background(Color.appBackground)
        // The dragon brings his own, in time with what he does. With Reduce Motion he holds still.
        .sensoryFeedback(.success, trigger: hasAppeared) { _, _ in reduceMotion }
        .onAppear { hasAppeared = true }
        .sheet(item: $viewModel.share) { viewModel in
            ShareWorkoutView(viewModel: viewModel)
        }
        .fullScreenCover(item: $viewModel.editedPlan) { plan in
            WorkoutTemplateEditorScreen(plan: plan)
        }
    }
}

// MARK: - WorkoutCompleteButtonsView
/// Share and Done next to each other. Done comes first where they don't fit.
private struct WorkoutCompleteButtonsView: View {
    let showsShare: Bool
    let onDone: () -> Void
    let onShare: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 10) {
                doneButton
                shareButton
            }
            // The bar would squeeze them, and the icon wouldn't fit.
            .fixedSize(horizontal: false, vertical: true)
        } else {
            HStack(spacing: 10) {
                shareButton
                doneButton
            }
        }
    }

    // MARK: - Private
    private var doneButton: some View {
        Button("Done", action: onDone)
            .buttonStyle(.filled)
    }

    @ViewBuilder
    private var shareButton: some View {
        if showsShare {
            Button(action: onShare) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .padding(.vertical, 8)
            }
            .buttonStyle(ButtonStyles.Filled(
                foregroundColor: .textPrimary,
                backgroundColor: .surface,
                borderColor: .border
            ))
        }
    }
}

// MARK: - WorkoutCompleteHeaderView
private struct WorkoutCompleteHeaderView: View {
    let content: WorkoutCompleteContent

    var body: some View {
        VStack(spacing: 4) {
            Text(content.title)
                .appFont(.display)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)

            if let growthText = content.growthText {
                Text(growthText)
                    .appFont(.title)
                    .foregroundStyle(.textAccent)
            }

            Group {
                Text(content.message)
                if let othersText = content.othersText {
                    Text(othersText)
                }
            }
            .appFont(.body)
            .foregroundStyle(.textSecondary)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - WorkoutCompleteStatsView
/// The workout in three tiles, one under the other at accessibility text sizes.
private struct WorkoutCompleteStatsView: View {
    let stats: [StatItem]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))

        layout {
            ForEach(stats) { stat in
                StatTileView(value: stat.value ?? "–", label: stat.label)
            }
        }
        .monospacedDigit()
        // As tall as the tallest: a long volume makes its text a little smaller.
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Previews
#Preview("Workout") {
    if let viewModel = WorkoutCompleteViewModel.preview(sessions: WorkoutSession.mockedHistory) {
        WorkoutCompleteView(viewModel: viewModel)
    }
}

#Preview("First workout") {
    if let viewModel = WorkoutCompleteViewModel.preview(sessions: Array(WorkoutSession.mockedHistory.prefix(1))) {
        WorkoutCompleteView(viewModel: viewModel)
    }
}

#Preview("Freestyle") {
    let session = WorkoutSession.mockedFreestyle
    if let viewModel = WorkoutCompleteViewModel.preview(sessions: WorkoutSession.mockedHistory.dropLast() + [session]) {
        WorkoutCompleteView(viewModel: viewModel)
    }
}

#Preview("Several at once") {
    if let viewModel = WorkoutCompleteViewModel.preview(sessions: WorkoutSession.mockedHistory, count: 3) {
        WorkoutCompleteView(viewModel: viewModel)
    }
}
