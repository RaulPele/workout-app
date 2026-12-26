//
//  PhoneWorkoutPresentation.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneWorkoutPresentation
/// The workout running on this iPhone, over the tabs: full screen, or minimised to the bar above them. Goes
/// inside `WorkoutCompletePresentation`, which waits for the full screen to close.
struct PhoneWorkoutPresentation: ViewModifier {

    // MARK: - Properties
    @Bindable var presenter: PhoneWorkoutPresenter

    // MARK: - Body
    func body(content: Content) -> some View {
        content
            .modifier(WorkoutBarAccessory(presenter: presenter))
            .fullScreenCover(item: $presenter.presented, onDismiss: presenter.presentedDidClose) { viewModel in
                PhoneWorkoutView(viewModel: viewModel, onDone: presenter.handleDoneTapped)
            }
            .holdsWorkoutComplete(while: presenter.presented != nil)
            .onChange(of: presenter.lifecycle) { _, _ in
                presenter.lifecycleDidChange()
            }
    }
}
