//
//  DeveloperFinishOptionsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperFinishOptionsView
/// "Finish a workout now" options: which workout, and whether to beat a best.
struct DeveloperFinishOptionsView: View {

    // MARK: - Properties
    @Bindable var viewModel: DeveloperViewModel

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.templates.isEmpty {
                Text("No workouts yet: add the sample workouts first.")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            } else {
                FlowLayout {
                    ForEach(viewModel.templates) { template in
                        ChipView(title: template.name, isSelected: viewModel.selectedTemplate?.id == template.id) {
                            viewModel.selectedTemplateID = template.id
                        }
                    }
                }
            }

            Toggle(isOn: $viewModel.finishesWithPR) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("With a PR")
                        .appFont(.headline)
                        .foregroundStyle(.textPrimary)
                    Text("The first set of the first lift with a history beats its best est. 1RM.")
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(.accent)
        }
    }
}
#endif
