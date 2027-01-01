//
//  SuggestWorkoutNoticeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SuggestWorkoutNoticeView
/// Too few exercises fit, or none, and what to change.
struct SuggestWorkoutNoticeView: View {

    // MARK: - Properties
    let notice: SuggestWorkoutNotice
    let onAction: (SuggestWorkoutNotice.Action) -> Void

    // MARK: - Body
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "info.circle")
                .appFont(.headline)
                .foregroundStyle(.textAccent)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(notice.title)
                        .appFont(.headline)
                        .foregroundStyle(.textPrimary)
                    Text(notice.message)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                }
                .accessibilityElement(children: .combine)

                if let action = notice.action {
                    Button {
                        onAction(action)
                    } label: {
                        Text(action.title)
                            .appFont(.body)
                            .fontWeight(.semibold)
                            .foregroundStyle(.textAccent)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    // The tap area is taller than it looks.
                    .padding(.vertical, -8)
                }
            }
        }
        .cardStyle(
            background: .surfaceRaised,
            cornerRadius: CardStyle.compactCornerRadius,
            padding: EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
        )
        .overlay {
            RoundedRectangle(cornerRadius: CardStyle.compactCornerRadius, style: .continuous)
                .strokeBorder(Color.borderDashed, lineWidth: 1)
        }
    }
}
