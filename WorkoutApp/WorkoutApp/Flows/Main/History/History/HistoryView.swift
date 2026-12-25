//
//  HistoryView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - HistoryView
/// The Sessions list, pushed from Progress's "All sessions": sessions logged on the watch, a card
/// per week with its totals, newest first, under the screen's title, with a filter by workout.
/// The system back button returns to Progress. Its rows zoom into Session detail through the stack
/// root's namespace.
struct HistoryView: View {

    // MARK: - Properties
    @State private var viewModel: HistoryViewModel
    private let transitionNamespace: Namespace.ID

    // MARK: - Initializers
    init(viewModel: HistoryViewModel, transitionNamespace: Namespace.ID) {
        self._viewModel = State(initialValue: viewModel)
        self.transitionNamespace = transitionNamespace
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Sessions")
                        .appFont(.largeTitle)
                        .foregroundStyle(.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, 20)

                    if viewModel.showsWorkoutFilter {
                        FilterChipBarView(
                            allTitle: "All workouts",
                            options: viewModel.workoutNames,
                            title: { $0 },
                            selection: $viewModel.selectedWorkoutName,
                            accessibilityLabel: "Filter by workout"
                        )
                    }
                }

                // Each week's heading brings its own space above it.
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(viewModel.sections) { section in
                        SessionWeekSectionView(
                            section: section,
                            transitionNamespace: transitionNamespace,
                            onSelect: viewModel.handleSessionTapped
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .background(Color.appBackground)
        .overlay {
            if viewModel.showsLoadError {
                EmptyStateView(
                    title: "Couldn't load your sessions",
                    message: viewModel.loadErrorMessage ?? "",
                    systemImage: "exclamationmark.triangle",
                    actionTitle: "Try Again",
                    action: { Task { await viewModel.load() } }
                )
            } else if viewModel.isEmpty {
                EmptyStateView(
                    title: "No workouts yet",
                    message: "Start a workout from your Apple Watch. Finished sessions show up here.",
                    systemImage: "applewatch"
                )
            } else if !viewModel.hasLoaded {
                ProgressView()
            }
        }
        .animation(.snappy, value: viewModel.selectedWorkoutName)
        // The title is in the content, so the bar shows only the back button; the title still
        // names this screen in the back menu.
        .navigationTitle("Sessions")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .refreshable {
            await viewModel.load()
        }
        .task {
            await viewModel.load()
        }
    }
}

// MARK: - Previews
#Preview("With sessions") {
    @Previewable @Namespace var namespace
    NavigationStack {
        HistoryView(
            viewModel: HistoryViewModel(
                workoutRepository: MockedWorkoutSessionRepository(),
                navigationManager: WorkoutSessionsNavigationManager()
            ),
            transitionNamespace: namespace
        )
    }
}

#Preview("Empty") {
    @Previewable @Namespace var namespace
    NavigationStack {
        HistoryView(
            viewModel: HistoryViewModel(
                workoutRepository: MockedWorkoutSessionEmptyRepository(),
                navigationManager: WorkoutSessionsNavigationManager()
            ),
            transitionNamespace: namespace
        )
    }
}
