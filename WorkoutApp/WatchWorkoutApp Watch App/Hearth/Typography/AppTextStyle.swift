//
//  AppTextStyle.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - AppTextStyle
/// The Watch's Hearth type scale. Titles and numbers use Bricolage Grotesque, everything else the
/// system font. Apply with `.appFont(_:)`, as on the iPhone.
///
/// Each style takes its size from one of Apple's watchOS text styles, so it gets smaller on small
/// Watches and follows Dynamic Type. The sizes below are the defaults on 40–42 mm and 44–49 mm.
/// None goes under 12 pt, even at the smallest text size.
enum AppTextStyle: CaseIterable {
    /// The one large number on a screen, such as the target reps. Bricolage ExtraBold 36 / 40.
    case display
    /// Numbers in rows and fields, such as Summary's totals. Bricolage ExtraBold 28 / 30.
    case stat
    /// A screen's message, such as "No workouts yet". Bricolage ExtraBold 16 / 17, so it stays on
    /// one line at 40 mm.
    case title
    /// Card titles, such as a workout's name. Bricolage SemiBold 19 / 20.
    case cardTitle
    /// Buttons. System Semibold 16 / 17.
    case headline
    /// Body text. System Regular 16 / 17.
    case body
    /// Secondary lines, the smallest text in the app. System Regular 14 / 15.
    case caption

    // MARK: - Properties
    /// The watchOS text style that sets this style's size.
    var textStyle: Font.TextStyle {
        switch self {
        case .display: .largeTitle
        case .stat: .title2
        case .cardTitle: .title3
        case .title, .headline: .headline
        case .body: .body
        case .caption: .caption2
        }
    }

    /// Bricolage's weight on its 200–800 `wght` axis, or `nil` for styles in the system font.
    private var bricolageWeight: CGFloat? {
        switch self {
        case .display, .stat, .title: 800
        case .cardTitle: 600
        case .headline, .body, .caption: nil
        }
    }

    private var usesTabularDigits: Bool {
        self == .display || self == .stat
    }

    // MARK: - Font
    /// The font at the Watch's current text size, with Bold Text applied when it's on.
    func font(in context: Font.Context, legibilityWeight: LegibilityWeight?) -> Font {
        let systemFont = Font.system(textStyle)
        guard let bricolageWeight else { return systemFont }

        let font = Font.bricolageGrotesque(
            size: systemFont.resolve(in: context).pointSize,
            weight: legibilityWeight == .bold ? bricolageWeight + 100 : bricolageWeight
        )
        return usesTabularDigits ? font.monospacedDigit() : font
    }
}

// MARK: - Previews
#Preview("Type scale") {
    ScrollView {
        VStack(alignment: .leading) {
            ForEach(AppTextStyle.allCases, id: \.self) { style in
                Text(verbatim: "\(style) 1:24")
                    .appFont(style)
                    .foregroundStyle(.textPrimary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .scenePadding(.horizontal)
    }
}
