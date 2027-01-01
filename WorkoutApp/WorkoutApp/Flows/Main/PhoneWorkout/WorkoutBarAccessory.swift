//
//  WorkoutBarAccessory.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutBarAccessory
/// Puts the running workout's bar above the tabs, and takes it away with the workout.
struct WorkoutBarAccessory: ViewModifier {

    // MARK: - Properties
    let presenter: PhoneWorkoutPresenter

    // MARK: - Body
    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content
                .tabViewBottomAccessory(isEnabled: presenter.current != nil) {
                    bar
                }
        } else if presenter.current != nil {
            // iOS 26.0 always shows the accessory, even an empty one.
            content
                .tabViewBottomAccessory {
                    bar
                }
        } else {
            content
        }
    }

    // MARK: - Private Views
    @ViewBuilder
    private var bar: some View {
        if let viewModel = presenter.current {
            WorkoutBarView(viewModel: viewModel, onOpen: presenter.open)
        }
    }
}
