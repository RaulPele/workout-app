//
//  YourEquipmentView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - YourEquipmentView
/// The equipment, changed later. Applies as you tap; Back is enough.
struct YourEquipmentView: View {

    // MARK: - Properties
    let viewModel: SuggestWorkoutViewModel

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                EquipmentChoicesView(viewModel: viewModel)

                Text("Body-weight exercises are always included.")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground)
        .navigationTitle("Your Equipment")
        .navigationBarTitleDisplayMode(.inline)
    }
}
