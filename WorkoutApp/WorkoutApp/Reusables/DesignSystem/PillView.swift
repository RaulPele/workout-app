//
//  PillView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - PillView
/// A small capsule label, used for targets ("3 × 10"), rest times and stats.
struct PillView: View {

    // MARK: - Style
    enum Style {
        /// `surfaceRaised` fill with primary text, for numbers and facts.
        case neutral
        /// Accent-tinted fill with accent text, for tags such as muscle groups.
        case accent
        /// No fill, a hairline `border` and secondary text, for quiet facts such as an exercise's
        /// muscles and equipment on Exercise detail.
        case outline
    }

    // MARK: - Properties
    let text: String
    var systemImage: String?
    var style: Style = .neutral
    /// Tabular digits so numbers ("3 × 10", "1:30") don't jiggle; turn off for words like muscle names.
    var isMonospaced = true

    // MARK: - Body
    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .imageScale(.small)
                    .foregroundStyle(iconColor)
            }

            Text(text)
                .monospacedDigit(isMonospaced)
        }
        .appFont(.caption)
        .fontWeight(style == .accent ? .semibold : .medium)
        .foregroundStyle(textColor)
        .padding(.horizontal, 10)
        .frame(minHeight: 26)
        .background(background, in: .capsule)
        .overlay {
            if style == .outline {
                Capsule().strokeBorder(Color.border, lineWidth: 1)
            }
        }
    }

    // MARK: - Private
    private var textColor: Color {
        switch style {
        case .neutral: .textPrimary
        case .accent: .textAccent
        case .outline: .textSecondary
        }
    }

    private var iconColor: Color {
        switch style {
        case .neutral, .outline: .textSecondary
        case .accent: .textAccent
        }
    }

    private var background: Color {
        switch style {
        case .neutral: .surfaceRaised
        case .accent: Color.accent.opacity(0.14)
        case .outline: .clear
        }
    }
}

// MARK: - Text Extension
private extension Text {
    @ViewBuilder
    func monospacedDigit(_ isOn: Bool) -> some View {
        if isOn {
            monospacedDigit()
        } else {
            self
        }
    }
}

// MARK: - Previews
#Preview {
    HStack {
        PillView(text: "3 × 10")
        PillView(text: "1:30 rest", systemImage: "timer")
        PillView(text: "Chest", style: .accent, isMonospaced: false)
        PillView(text: "Barbell", style: .outline, isMonospaced: false)
    }
    .cardStyle()
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
