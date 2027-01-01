//
//  ExerciseListFiltersView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseListFiltersView
/// What's above the exercise list: the search field, the filter chips, how many exercises are left, and the
/// equipment menu. It runs edge to edge: place it outside the screen's side padding.
struct ExerciseListFiltersView: View {

    // MARK: - Properties
    @Bindable var list: ExerciseListModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SearchField(
                prompt: dynamicTypeSize.isAccessibilitySize ? "Search" : "Search exercises",
                text: $list.filter.searchText
            )
            .padding(.horizontal, 20)

            FilterChipBarView(
                allTitle: "All",
                options: ExerciseListGroup.choices,
                title: \.title,
                selection: $list.filter.group,
                accessibilityLabel: "Filter by muscle"
            )

            if list.showsCountAndEquipment {
                let layout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                    : AnyLayout(HStackLayout(spacing: 8))
                layout {
                    Text(list.countText)
                        .appFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ExerciseListEquipmentMenuView(mine: list.myEquipment, selection: $list.filter.equipment)
                        // The count is short, so a long name can have more than half the row.
                        .layoutPriority(1)
                }
                .padding(.horizontal, 20)
                // The menu's tap area is taller than it looks.
                .padding(.vertical, -9)
            }
        }
    }
}
