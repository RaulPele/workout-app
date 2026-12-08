//
//  SessionWeekSectionView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - SessionWeekSectionView
/// One week in History: its heading and totals over a card of session rows.
struct SessionWeekSectionView: View {

    // MARK: - Properties
    let section: SessionSection
    let transitionNamespace: Namespace.ID
    let onSelect: (WorkoutSession) -> Void

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(title: section.title, subtitle: section.summary.text)

            RowsCardView(items: section.sessions) { session in
                Button {
                    onSelect(session)
                } label: {
                    SessionRowView(session: session)
                }
                .buttonStyle(.plain)
                .matchedTransitionSource(id: session.id, in: transitionNamespace)
            }
        }
    }
}

// MARK: - Previews
#Preview {
    @Previewable @Namespace var namespace

    ScrollView {
        LazyVStack(alignment: .leading, spacing: 4) {
            ForEach(SessionSection.grouped(WorkoutSession.mockedHistory)) { section in
                SessionWeekSectionView(section: section, transitionNamespace: namespace) { _ in }
            }
        }
        .padding(.horizontal, 20)
    }
    .background(Color.appBackground)
}
