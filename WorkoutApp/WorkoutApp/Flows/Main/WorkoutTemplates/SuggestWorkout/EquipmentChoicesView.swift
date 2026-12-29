//
//  EquipmentChoicesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - EquipmentChoicesView
/// Full gym, some equipment or none. "Some equipment" opens to pick which.
struct EquipmentChoicesView: View {

    // MARK: - Properties
    let viewModel: SuggestWorkoutViewModel

    // MARK: - Body
    var body: some View {
        VStack(spacing: 10) {
            ForEach(AvailableEquipment.Kind.allCases, id: \.self) { kind in
                let isSelected = viewModel.equipment.kind == kind

                RadioCardView(title: kind.title, caption: kind.caption, isSelected: isSelected) {
                    viewModel.handleEquipmentKindTapped(kind)
                } content: {
                    if isSelected, kind == .some {
                        FlowLayout {
                            ForEach(TrainingEquipment.choices, id: \.self) { item in
                                ChipView(title: item.displayName, isSelected: viewModel.equipment.picks.contains(item)) {
                                    viewModel.handleEquipmentTapped(item)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 14)
                        .transition(.opacity)
                    }
                }
            }
        }
        .animation(.snappy, value: viewModel.equipment.kind)
    }
}
