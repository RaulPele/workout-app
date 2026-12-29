//
//  ExerciseLibraryRowButton.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExerciseLibraryRowButton
/// A library row that opens the exercise's detail, with Edit and Delete in its context menu and
/// accessibility actions. A row for an exercise that isn't in the library (one that only lives in
/// old sessions) passes `nil` for both and gets no menu: there's nothing to edit or delete.
struct ExerciseLibraryRowButton<Label: View>: View {

    // MARK: - Properties
    let onOpen: () -> Void
    let onEdit: (() -> Void)?
    let onDelete: (() -> Void)?
    private let label: Label

    // MARK: - Initializers
    init(
        onOpen: @escaping () -> Void,
        onEdit: (() -> Void)?,
        onDelete: (() -> Void)?,
        @ViewBuilder label: () -> Label
    ) {
        self.onOpen = onOpen
        self.onEdit = onEdit
        self.onDelete = onDelete
        self.label = label()
    }

    // MARK: - Body
    var body: some View {
        let button = Button(action: onOpen) {
            label
        }
        .buttonStyle(.plain)

        if let onEdit, let onDelete {
            button
                .contentShape(.contextMenuPreview, .rect(cornerRadius: CardStyle.compactCornerRadius))
                .contextMenu {
                    Button("Edit", systemImage: "pencil", action: onEdit)
                    Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
                }
                .accessibilityAction(named: "Edit", onEdit)
                .accessibilityAction(named: "Delete", onDelete)
        } else {
            button
        }
    }
}

// MARK: - ExerciseRowView
extension ExerciseLibraryRowButton where Label == ExerciseRowView {

    /// The plain row: name, muscles and equipment. Only the user's own exercises can be edited and deleted.
    init(
        item: ExerciseListItem,
        listedMuscle: MuscleGroup?,
        onOpen: @escaping () -> Void,
        onEdit: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.init(onOpen: onOpen, onEdit: item.isYours ? onEdit : nil, onDelete: item.isYours ? onDelete : nil) {
            ExerciseRowView(
                definition: item.definition,
                isYours: item.isYours,
                listedMuscle: listedMuscle,
                accessory: .chevron
            )
        }
    }
}
