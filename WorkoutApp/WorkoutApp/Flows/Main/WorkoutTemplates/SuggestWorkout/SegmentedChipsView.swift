//
//  SegmentedChipsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SegmentedChipsView
/// A few chips to pick one from, in a row of equal widths. When they don't fit, they wrap.
struct SegmentedChipsView<Option: Hashable>: View {

    // MARK: - Properties
    let options: [Option]
    let title: (Option) -> String
    /// For VoiceOver: "45 minutes" for "45".
    let spokenTitle: (Option) -> String
    let selection: Option
    let onSelect: (Option) -> Void

    // MARK: - Body
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                chips(style: .segment)
            }

            FlowLayout {
                chips(style: .option)
            }
        }
    }

    // MARK: - Private Methods
    private func chips(style: ChipView.Style) -> some View {
        ForEach(options, id: \.self) { option in
            ChipView(title: title(option), isSelected: selection == option, style: style) {
                onSelect(option)
            }
            .accessibilityLabel(spokenTitle(option))
        }
    }
}
