//
//  ActiveSetContent.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - ActiveSetContent
/// The current set's target above its buttons.
struct ActiveSetContent: View {

    // MARK: - Properties
    let viewModel: ExerciseTrackingViewModel
    let size: SetTargetSize

    @State private var logButtonHeight: CGFloat = 44

    // MARK: - Body
    var body: some View {
        VStack {
            SetTargetView(viewModel: viewModel, size: size)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            HStack {
                Button("Log set", action: viewModel.openLogSheet)
                    .buttonStyle(.primaryAction)
                    .accessibilityIdentifier(WatchAccessibilityID.ActiveSet.log)
                    .onGeometryChange(for: CGFloat.self, of: \.size.height) { logButtonHeight = $0 }

                if viewModel.canSwap {
                    SwapExerciseButton(size: logButtonHeight, action: viewModel.openSwapSheet)
                }
            }
            .dimmedInAlwaysOn()
        }
        .scenePadding(.horizontal)
    }
}
