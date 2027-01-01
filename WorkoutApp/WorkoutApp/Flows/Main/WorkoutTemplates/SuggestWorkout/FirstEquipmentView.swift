//
//  FirstEquipmentView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - FirstEquipmentView
/// "What can you train with?", asked the first time instead of the choices.
struct FirstEquipmentView: View {

    // MARK: - Properties
    let viewModel: SuggestWorkoutViewModel

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("What can you train with?")
                        .appFont(.largeTitle)
                        .foregroundStyle(.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("You're asked once. Change it any time when you ask for a workout.")
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                }

                EquipmentChoicesView(viewModel: viewModel)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom) {
            BottomActionBar(title: "Continue", action: viewModel.handleContinueTapped)
        }
    }
}
