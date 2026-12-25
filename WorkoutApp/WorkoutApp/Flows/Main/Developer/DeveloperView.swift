//
//  DeveloperView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperView
/// DEBUG-only tools for checking stats on a device with no real workouts: add sample workouts and
/// history, set up a streak, finish a workout now, replay the dragon's moments and the achievements,
/// remove what was added, and read out the stats engine.
struct DeveloperView: View {

    // MARK: - Properties
    @Bindable var viewModel: DeveloperViewModel

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Debug builds only. Nothing here reads from or writes to Apple Health: sample sessions get a made-up heart-rate curve.")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 12) {
                    Text("On this iPhone")
                        .appFont(.title2)
                        .foregroundStyle(.textPrimary)
                        .accessibilityAddTraits(.isHeader)

                    StatGridView(stats: viewModel.dataCounts, valueStyle: .title)
                }
                .cardStyle()

                DeveloperReadOutCardView(items: viewModel.readOut)

                DeveloperActionCardView(
                    title: "Sample workouts",
                    message: "Push, Pull and Leg Day from catalog exercises, which also join your Exercises library. They sync to your Apple Watch like any workout.",
                    buttonTitle: "Add sample workouts",
                    isDisabled: viewModel.isWorking
                ) {
                    await viewModel.addSampleWorkouts()
                }

                DeveloperActionCardView(
                    title: "Sample history",
                    message: "Sessions ending today from the workouts here, or the sample ones when there are none. Replaces earlier sample sessions.",
                    buttonTitle: "Add \(viewModel.historyLength.title) of history",
                    isDisabled: viewModel.isWorking
                ) {
                    await viewModel.addSampleHistory()
                } content: {
                    FlowLayout {
                        ForEach(SampleHistoryLength.allCases) { length in
                            ChipView(title: length.title, isSelected: viewModel.historyLength == length) {
                                viewModel.historyLength = length
                            }
                        }
                    }
                }

                DeveloperActionCardView(
                    title: "Streak",
                    message: "Sessions that make exactly this streak, to see Home's streak card in any state. Replaces earlier sample sessions.",
                    buttonTitle: "Set up a \(viewModel.streakLength)-day streak",
                    isDisabled: viewModel.isWorking
                ) {
                    await viewModel.setUpStreak()
                } content: {
                    DeveloperStreakOptionsView(viewModel: viewModel)
                }

                DeveloperActionCardView(
                    title: "Finish a workout now",
                    message: "Saves a session ending now through the inbox a watch session takes, so Workout complete shows it once this screen is closed.",
                    buttonTitle: "Finish \(viewModel.selectedTemplate?.name ?? "workout")",
                    isDisabled: viewModel.isWorking || viewModel.selectedTemplate == nil
                ) {
                    await viewModel.finishWorkoutNow()
                } content: {
                    DeveloperFinishOptionsView(viewModel: viewModel)
                }

                DeveloperActionCardView(
                    title: "Replay a moment",
                    message: "Workout complete with a made-up workout, to see and feel the dragon's transitions and each milestone. Saves nothing.",
                    buttonTitle: "Play \(viewModel.selectedMoment.title)",
                    isDisabled: viewModel.isWorking
                ) {
                    viewModel.replaySelectedMoment()
                } content: {
                    DeveloperMomentOptionsView(selection: $viewModel.selectedMoment)
                }

                Button("Remove sample data") {
                    viewModel.isConfirmingRemoval = true
                }
                .buttonStyle(
                    ButtonStyles.Filled(
                        foregroundColor: .danger,
                        backgroundColor: .surface,
                        borderColor: .border,
                        cornerRadius: CardStyle.compactCornerRadius
                    )
                )
                .disabled(!viewModel.hasSampleData || viewModel.isWorking)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .background(Color.appBackground)
        .safeAreaInset(edge: .bottom) {
            if viewModel.isWorking || viewModel.statusMessage != nil {
                DeveloperStatusView(message: viewModel.statusMessage, isWorking: viewModel.isWorking)
            }
        }
        .task {
            await viewModel.load()
        }
        .fullScreenCover(item: $viewModel.replay) { replay in
            WorkoutCompleteView(viewModel: replay)
        }
        .alert("Remove sample data?", isPresented: $viewModel.isConfirmingRemoval) {
            Button("Remove", role: .destructive) {
                Task { await viewModel.removeSampleData() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(viewModel.removalSummary)
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        DeveloperView(
            viewModel: DeveloperViewModel(
                sessionRepository: MockedWorkoutSessionRepository(),
                templateRepository: MockedWorkoutRepository(),
                libraryRepository: MockedUserExerciseLibraryRepository(),
                statsService: MockedWorkoutStatsService(),
                dragonRepository: MockedDragonStateRepository(),
                sampleStore: SampleDataStore(fileURL: .temporaryDirectory.appending(path: "preview-sample-data.json")),
                sessionInbox: WorkoutSessionInbox(
                    repository: MockedWorkoutSessionRepository(),
                    dragonRepository: MockedDragonStateRepository(),
                    directory: .temporaryDirectory.appending(path: "PreviewInbox", directoryHint: .isDirectory)
                )
            )
        )
        .navigationTitle("Developer")
        .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
