//
//  ValueRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ValueRowView
/// A row that opens a screen, with what it's set to now: "Equipment, Full gym". At accessibility text sizes the
/// value goes under the title.
struct ValueRowView: View {

    // MARK: - Properties
    let title: String
    let value: String
    let onOpen: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(spacing: 8))

        Button(action: onOpen) {
            HStack(spacing: 8) {
                layout {
                    Text(title)
                        .appFont(.headline)
                        .foregroundStyle(.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(value)
                        .appFont(.body)
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
                }

                Image(systemName: "chevron.right")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
                    .accessibilityHidden(true)
            }
            .padding(.leading, 16)
            .padding(.trailing, 14)
            .padding(.vertical, 6)
            .frame(minHeight: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}
