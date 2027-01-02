//
//  PhoneWorkoutPresentation.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneWorkoutPresentation
/// The workout running on this iPhone or on the Watch, over the tabs: full screen, or minimised to the bar above
/// them. Also starting one on the Watch, and the question about one the app closed on. Goes inside
/// `WorkoutCompletePresentation`, which waits for them to close.
struct PhoneWorkoutPresentation: ViewModifier {

    // MARK: - Properties
    @Bindable var presenter: PhoneWorkoutPresenter

    @Environment(OpenPresentations.self) private var openPresentations: OpenPresentations?
    @Environment(\.scenePhase) private var scenePhase

    private var isClear: Bool {
        openPresentations?.isEmpty ?? true
    }

    private var canAskAboutUnfinished: Bool {
        presenter.needsToAskAboutUnfinished && isClear && scenePhase == .active
    }

    // MARK: - Body
    func body(content: Content) -> some View {
        content
            .modifier(WorkoutBarAccessory(presenter: presenter))
            .fullScreenCover(item: $presenter.presented, onDismiss: presenter.presentedDidClose) { screen in
                ZStack {
                    switch screen {
                    case .watchStart(let viewModel):
                        WatchStartView(viewModel: viewModel)
                    case .workout(let viewModel) where viewModel.isOnWatch:
                        WatchWorkoutView(viewModel: viewModel)
                            .id(ObjectIdentifier(viewModel))
                    case .workout(let viewModel):
                        PhoneWorkoutView(viewModel: viewModel, onDone: presenter.handleDoneTapped)
                            .id(ObjectIdentifier(viewModel))
                    }
                }
                .animation(.snappy, value: screen.isStarting)
            }
            .holdsWorkoutComplete(while: presenter.presented != nil)
            .sheet(
                item: $presenter.unfinishedQuestion,
                onDismiss: presenter.unfinishedQuestionDidClose
            ) { question in
                UnfinishedWorkoutQuestionView(question: question, onAnswer: presenter.handleUnfinishedAnswer)
            }
            .holdsWorkoutComplete(while: presenter.unfinishedQuestion != nil)
            .onChange(of: presenter.lifecycle, initial: true) { _, _ in
                presenter.lifecycleDidChange(canOpen: isClear)
            }
            .onChange(of: presenter.watchState, initial: true) { _, _ in
                presenter.watchStateDidChange()
            }
            .onChange(of: canAskAboutUnfinished, initial: true) { _, canAsk in
                if canAsk {
                    presenter.askAboutUnfinished()
                }
            }
    }
}
