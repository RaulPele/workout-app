//
//  SessionDetailView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - SessionDetailView
/// What was done in one session: when, the totals, the heart rate when Apple Health has it, then
/// every exercise with its sets, est. 1RMs and PRs. An exercise's header opens its progress. A
/// session without a workout can be saved as one.
/// It owns its view model, so the heart-rate read and the stats subscription survive re-renders of
/// the destination.
struct SessionDetailView: View {

    // MARK: - Properties
    @State private var viewModel: SessionDetailViewModel

    // MARK: - Initializers
    init(viewModel: SessionDetailViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        @Bindable var viewModel = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SessionDetailHeaderView(title: viewModel.title, dateText: viewModel.dateText)

                SessionStatsCardView(stats: viewModel.stats)

                if let saveAsWorkout = viewModel.saveAsWorkout, saveAsWorkout.state == .unsaved {
                    SaveAsWorkoutCardView(message: saveAsWorkout.message, onSave: viewModel.handleSaveAsWorkoutTapped)
                }

                // Nothing while it loads: the read usually finishes during the push, and a
                // placeholder would leave a gap for every session without heart rate.
                if case .chart(let chart) = viewModel.heartRate {
                    SessionHeartRateCardView(chart: chart)
                }

                if viewModel.exercises.isEmpty {
                    Text("No sets were logged in this session.")
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                        .cardStyle()
                } else {
                    ForEach(viewModel.exercises) { item in
                        PerformedExerciseCardView(item: item) {
                            viewModel.handleExerciseTapped(item)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .background(Color.appBackground)
        .task {
            await viewModel.loadHeartRate()
        }
        // The header shows the name, so the bar doesn't; the title still names this screen in
        // the back menu.
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .toolbar {
            if viewModel.showsShare {
                // Never disabled, though the stats arrive just after the screen: the bar only
                // redraws a button after the push, so it would stay grey while it already works.
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Share workout", systemImage: "square.and.arrow.up", action: viewModel.handleShareTapped)
                }
            }
        }
        .sheet(item: $viewModel.share) { viewModel in
            ShareWorkoutView(viewModel: viewModel)
        }
        .fullScreenCover(item: $viewModel.editedPlan) { plan in
            WorkoutTemplateEditorScreen(plan: plan)
        }
        .holdsWorkoutComplete(while: viewModel.share != nil || viewModel.editedPlan != nil)
    }
}

// MARK: - Previews
#Preview("With a PR") {
    let stats = WorkoutStats(sessions: WorkoutSession.mockedHistory)
    let session = WorkoutSession.mockedHistory.first { !stats.prSetIDs(inSessionWithID: $0.id).isEmpty } ?? .mocked1
    NavigationStack {
        SessionDetailView(viewModel: .preview(session: session))
    }
}

#Preview("Freestyle") {
    NavigationStack {
        SessionDetailView(viewModel: .preview(session: .mockedFreestyle))
    }
}

#Preview("Without heart rate") {
    NavigationStack {
        SessionDetailView(viewModel: .preview(session: .mockedWithoutHealthData))
    }
}

#Preview("Bodyweight exercise") {
    let session = WorkoutSession.mockedHistory.first { session in
        session.performedExercises.contains { $0.sets.contains { $0.weight == 0 } }
    } ?? .mocked1
    NavigationStack {
        SessionDetailView(viewModel: .preview(session: session))
    }
}
