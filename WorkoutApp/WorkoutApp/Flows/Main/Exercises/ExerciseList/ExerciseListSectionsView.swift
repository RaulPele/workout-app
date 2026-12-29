//
//  ExerciseListSectionsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseListSectionsView
/// The exercise list's cards. Put it straight in the screen's `LazyVStack` (with no spacing), so rows are
/// only made once they come on screen.
struct ExerciseListSectionsView<Row: View>: View {

    // MARK: - Properties
    let sections: [ExerciseListSection]
    /// Shows a muscle's whole list.
    var onSeeAll: (MuscleGroup) -> Void = { _ in }
    @ViewBuilder let row: (ExerciseListItem, ExerciseListSection) -> Row

    // MARK: - Body
    var body: some View {
        ForEach(sections) { section in
            if let title = section.title {
                ExerciseListSectionHeaderView(title: title)
                    .padding(.top, section.id == sections.first?.id ? 0 : 18)
                    .padding(.bottom, 8)
            }

            ForEach(section.items) { item in
                row(item, section)
                    .rowsCardSegment(
                        isFirst: item.id == section.items.first?.id,
                        isLast: item.id == section.items.last?.id && section.seeAll == nil
                    )
            }

            if let seeAll = section.seeAll {
                ExerciseListSeeAllRowView(
                    count: seeAll.count,
                    spokenTitle: "See all \(seeAll.count) \(seeAll.muscle.displayName) exercises"
                ) {
                    onSeeAll(seeAll.muscle)
                }
                .rowsCardSegment(isFirst: false, isLast: true)
            }
        }
    }
}
