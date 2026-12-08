//
//  SessionDetailView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - SessionDetailView
/// What was done in one session: when, the totals, then every exercise with its sets.
struct SessionDetailView: View {

    // MARK: - Properties
    let viewModel: SessionDetailViewModel

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SessionDetailHeaderView(title: viewModel.title, dateText: viewModel.dateText)

                SessionStatsCardView(stats: viewModel.stats)

                if viewModel.session.performedExercises.isEmpty {
                    Text("No sets were logged in this session.")
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                        .cardStyle()
                } else {
                    ForEach(viewModel.session.performedExercises) { performedExercise in
                        PerformedExerciseCardView(performedExercise: performedExercise)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .background(Color.appBackground)
        // The header shows the name, so the bar doesn't; the title still names this screen in
        // the back menu.
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
    }
}

// MARK: - Previews
#Preview("With health data") {
    NavigationStack {
        SessionDetailView(viewModel: SessionDetailViewModel(session: WorkoutSession.mockedHistory[0]))
    }
}

#Preview("Without health data") {
    NavigationStack {
        SessionDetailView(viewModel: SessionDetailViewModel(session: .mockedWithoutHealthData))
    }
}
