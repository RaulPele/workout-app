//
//  WorkoutSheetHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - WorkoutSheetHeaderView
/// Close, and the title in the middle, at the top of a sheet about a workout.
struct WorkoutSheetHeaderView: View {

    // MARK: - Properties
    var title: String?
    let onClose: () -> Void

    // MARK: - Body
    var body: some View {
        ZStack {
            if let title {
                Text(title)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }

            Button("Close", systemImage: "xmark", action: onClose)
                .buttonStyle(.icon(.secondary))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(EdgeInsets(top: 20, leading: 20, bottom: 12, trailing: 20))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
