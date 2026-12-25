//
//  YourDragonView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - YourDragonView
/// The dragon's own screen, pushed from Home's streak card: how hot he burns, the last four
/// weeks, how he grows and what he can wear.
struct YourDragonView: View {

    // MARK: - Properties
    @State private var viewModel: YourDragonViewModel

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var scrollPosition = ScrollPosition(edge: .top)

    // MARK: - Initializers
    init(viewModel: YourDragonViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            if let content = viewModel.content {
                VStack(spacing: 14) {
                    YourDragonHeaderView(content: content, reaction: viewModel.reaction)

                    StatGridView(stats: content.stats, valueStyle: .title)
                        .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: CardStyle.rowPadding)
                        .padding(.top, 4)

                    HeatScaleCardView(heat: content.dragon.heat)

                    TrainingCalendarCardView(calendar: content.calendar)

                    DragonGrowthCardView(growth: content.growth, ringColor: content.dragon.heat.color)

                    WardrobeCardView(stage: content.dragon.stage, items: content.wardrobe) { item in
                        Task { await viewModel.handleWardrobeTapped(item) }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .scrollPosition($scrollPosition)
        .background(Color.appBackground)
        .navigationTitle("Your dragon")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Couldn't save his outfit", isPresented: $viewModel.isShowingSaveError) {
            Button("OK") {}
        } message: {
            Text("Please try again.")
        }
        .holdsWorkoutComplete(while: viewModel.isShowingSaveError)
        .onChange(of: viewModel.reaction) {
            // The wardrobe is at the bottom: back up to him, to see how it looks.
            guard !reduceMotion else { return }
            withAnimation(.snappy) {
                scrollPosition.scrollTo(edge: .top)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                viewModel.refreshNow()
            }
        }
    }
}

// MARK: - Previews
private struct YourDragonPreview: View {
    let weeks: Int
    var outfit = DragonOutfit()

    var body: some View {
        // Tuesday 22 December 2026.
        let now = Date(timeIntervalSince1970: 1_797_951_600)
        NavigationStack {
            YourDragonView(viewModel: YourDragonViewModel(
                statsService: MockedWorkoutStatsService(
                    sessions: SampleHistory(weeks: weeks, now: now).sessions,
                    now: now
                ),
                dragonRepository: MockedDragonStateRepository(state: DragonState(outfit: outfit))
            ))
        }
    }
}

#Preview("Hatchling") {
    YourDragonPreview(weeks: 12)
}

#Preview("First week") {
    YourDragonPreview(weeks: 1)
}

#Preview("Young, all dressed up") {
    YourDragonPreview(weeks: 52, outfit: DragonOutfit(headwear: .cap, neckwear: .scarf))
}

#Preview("Egg") {
    YourDragonPreview(weeks: 0)
}

#Preview("Large text") {
    YourDragonPreview(weeks: 12)
        .dynamicTypeSize(.accessibility3)
}
