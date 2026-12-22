//
//  LogSetValueView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - LogSetValueView
/// A field's number and its unit, such as "82.5 kg".
struct LogSetValueView: View {

    // MARK: - Properties
    let value: String
    /// Left out when large text leaves room for the number only.
    let unit: String?
    let style: AppTextStyle
    let isFocused: Bool

    // MARK: - Body
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(value)
                .appFont(style)
                .foregroundStyle(isFocused ? .accent : .textPrimary)

            if let unit {
                Text(unit)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}
