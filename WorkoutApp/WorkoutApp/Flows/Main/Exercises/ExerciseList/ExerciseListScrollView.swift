//
//  ExerciseListScrollView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseListScrollView
/// The scrolling screen around the exercise list: an optional header, the search and filters, then the rows
/// or what to do when there are none.
struct ExerciseListScrollView<Header: View, Rows: View>: View {

    // MARK: - Properties
    let list: ExerciseListModel
    /// Pull to refresh, when set.
    var onRefresh: (() async -> Void)?
    /// Goes in a `LazyVStack` without spacing: `ExerciseListSectionsView`, and what's before it.
    @ViewBuilder let rows: Rows
    @ViewBuilder let header: Header
    /// Opens New Exercise with this name filled in, which can be empty.
    let onCreate: (String) -> Void

    @State private var position = ScrollPosition(edge: .top)

    // MARK: - Body
    var body: some View {
        let content = VStack(alignment: .leading, spacing: 14) {
            header

            ExerciseListFiltersView(list: list)

            if let emptyState = list.emptyState {
                ExerciseListEmptyStateView(
                    state: emptyState,
                    filter: Bindable(list).filter,
                    onCreate: onCreate
                )
            } else {
                LazyVStack(alignment: .leading, spacing: 0) {
                    rows
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 16)

        Group {
            if let onRefresh {
                RefreshableScrollView(onRefresh: onRefresh) { content }
            } else {
                ScrollView { content }
            }
        }
        .scrollPosition($position)
        .scrollDismissesKeyboard(.immediately)
        .background(Color.appBackground)
        // Another list, so from its start. "See all" can be far down.
        .onChange(of: list.filter) {
            position.scrollTo(edge: .top)
        }
    }
}

extension ExerciseListScrollView where Header == EmptyView {
    init(
        list: ExerciseListModel,
        @ViewBuilder rows: () -> Rows,
        onCreate: @escaping (String) -> Void
    ) {
        self.init(list: list, rows: rows, header: { EmptyView() }, onCreate: onCreate)
    }
}
