//
//  WorkoutCompletePresentation.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WorkoutCompletePresentation
/// Shows Workout complete over the tabs, as soon as the app is in front and nothing else is open.
struct WorkoutCompletePresentation: ViewModifier {

    // MARK: - Properties
    let onOpenSession: (WorkoutSession) -> Void
    @State private var presenter: WorkoutCompletePresenter
    @State private var openPresentations = OpenPresentations()
    @State private var id = UUID()

    @Environment(\.scenePhase) private var scenePhase

    private var canPresent: Bool {
        presenter.hasNews && presenter.presented == nil && openPresentations.isEmpty && scenePhase == .active
    }

    // MARK: - Initializers
    init(
        statsService: any WorkoutStatsServiceProtocol,
        dragonRepository: any DragonStateRepositoryProtocol,
        workoutRepository: any WorkoutRepository,
        onOpenSession: @escaping (WorkoutSession) -> Void
    ) {
        self.onOpenSession = onOpenSession
        self._presenter = State(wrappedValue: WorkoutCompletePresenter(
            statsService: statsService,
            dragonRepository: dragonRepository,
            workoutRepository: workoutRepository
        ))
    }

    // MARK: - Body
    func body(content: Content) -> some View {
        content
            .environment(openPresentations)
            .fullScreenCover(item: $presenter.presented) { viewModel in
                WorkoutCompleteView(viewModel: viewModel)
            }
            .onChange(of: presenter.presented == nil) { _, isClosed in
                openPresentations.setOpen(!isClosed, for: id)
            }
            .onChange(of: canPresent, initial: true) { _, canPresent in
                if canPresent {
                    presenter.present(onOpenSession: onOpenSession)
                }
            }
    }
}
