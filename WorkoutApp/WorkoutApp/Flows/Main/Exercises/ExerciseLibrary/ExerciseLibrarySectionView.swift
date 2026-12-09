//
//  ExerciseLibrarySectionView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ExerciseLibrarySectionView
/// One muscle group in the library: a small uppercase label over a card of exercise rows.
struct ExerciseLibrarySectionView: View {

    // MARK: - Properties
    let section: ExerciseSection
    let onOpen: (ExerciseDefinition) -> Void
    let onEdit: (ExerciseDefinition) -> Void
    let onDelete: (ExerciseDefinition) -> Void

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(section.title)
                .appFont(.caption)
                .fontWeight(.semibold)
                .textCase(.uppercase)
                .tracking(0.7)
                .foregroundStyle(.textSecondary)
                .accessibilityAddTraits(.isHeader)

            RowsCardView(items: section.definitions) { definition in
                ExerciseLibraryRowButton(
                    definition: definition,
                    onOpen: { onOpen(definition) },
                    onEdit: { onEdit(definition) },
                    onDelete: { onDelete(definition) }
                )
            }
        }
    }
}

// MARK: - Previews
#Preview {
    ExerciseLibrarySectionView(
        section: ExerciseSection(id: "chest", title: "Chest", definitions: [.mockedBBBenchPress, .mockedPullUp]),
        onOpen: { _ in },
        onEdit: { _ in },
        onDelete: { _ in }
    )
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
