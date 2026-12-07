//
//  Typography.swift
//  WorkoutApp
//
//  Created by Raul Pele on 07.12.2026.
//

import CoreText
import SwiftUI
import UIKit

// MARK: - AppTextStyle
/// The Hearth type scale. Titles and numbers use Bricolage Grotesque, everything else SF Pro.
/// Apply with `.appFont(_:)`; every style scales with Dynamic Type.
enum AppTextStyle: CaseIterable {
    /// Hero numbers, such as a workout's total volume. Bricolage ExtraBold 34.
    case display
    /// Screen titles. Bricolage ExtraBold 30.
    case largeTitle
    /// Card titles and the workout name field. Bricolage SemiBold 20.
    case title
    /// Section headers. Bricolage SemiBold 18.
    case title2
    /// Numbers in stat tiles. Bricolage ExtraBold 22.
    case stat
    /// Row titles and buttons. SF Pro Semibold 16.
    case headline
    /// Body text. SF Pro Regular 15.
    case body
    /// Secondary lines, metadata and footnotes. SF Pro Regular 13.
    case caption

    // MARK: - Properties
    /// The size at the default Dynamic Type setting.
    var baseSize: CGFloat {
        switch self {
        case .display: 34
        case .largeTitle: 30
        case .title: 20
        case .title2: 18
        case .stat: 22
        case .headline: 16
        case .body: 15
        case .caption: 13
        }
    }

    /// The system text style whose Dynamic Type curve this style follows.
    var relativeTextStyle: UIFont.TextStyle {
        switch self {
        case .display, .largeTitle: .largeTitle
        case .title, .title2: .title3
        case .stat: .title2
        case .headline: .headline
        case .body: .body
        case .caption: .footnote
        }
    }

    var usesDisplayFont: Bool {
        switch self {
        case .display, .largeTitle, .title, .title2, .stat: true
        case .headline, .body, .caption: false
        }
    }

    /// Weight on the 100–900 scale (the font's `wght` axis).
    var weight: CGFloat {
        switch self {
        case .display, .largeTitle, .stat: 800
        case .title, .title2, .headline: 600
        case .body, .caption: 400
        }
    }

    var usesTabularDigits: Bool {
        self == .display || self == .stat
    }

    // MARK: - Font
    /// The font at a given Dynamic Type size, with Bold Text applied when it's on.
    func font(dynamicTypeSize: DynamicTypeSize, legibilityWeight: LegibilityWeight?) -> Font {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(dynamicTypeSize))
        let size = UIFontMetrics(forTextStyle: relativeTextStyle).scaledValue(for: baseSize, compatibleWith: traits)
        let weight = legibilityWeight == .bold ? min(self.weight + 100, 900) : self.weight

        let font: Font = usesDisplayFont
            ? .bricolageGrotesque(size: size, weight: weight)
            : .system(size: size, weight: Font.Weight(wght: weight))
        return usesTabularDigits ? font.monospacedDigit() : font
    }
}

// MARK: - AppFontModifier
private struct AppFontModifier: ViewModifier {
    let style: AppTextStyle

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight

    func body(content: Content) -> some View {
        content.font(style.font(dynamicTypeSize: dynamicTypeSize, legibilityWeight: legibilityWeight))
    }
}

// MARK: - View Extension
extension View {
    /// Sets the font to a style from the Hearth type scale.
    func appFont(_ style: AppTextStyle) -> some View {
        modifier(AppFontModifier(style: style))
    }
}

// MARK: - Font Extension
extension Font {
    /// Bricolage Grotesque (bundled variable font) at an exact weight, with its optical size set to
    /// the point size. SwiftUI's `.weight(_:)` would snap to the font's 14 pt or 96 pt optical size,
    /// which looks cramped at title sizes, so the axes are set directly.
    static func bricolageGrotesque(size: CGFloat, weight: CGFloat) -> Font {
        let descriptor = CTFontDescriptorCreateWithAttributes([
            kCTFontFamilyNameAttribute: "Bricolage Grotesque",
            kCTFontVariationAttribute: [
                VariationAxis.weight: min(max(weight, 200), 800),
                VariationAxis.opticalSize: min(max(size, 12), 96)
            ]
        ] as CFDictionary)
        return Font(CTFontCreateWithFontDescriptor(descriptor, size, nil))
    }

    // MARK: - Private
    /// OpenType axis tags as the four-character integers Core Text expects.
    private enum VariationAxis {
        static let weight = 0x7767_6874 // 'wght'
        static let opticalSize = 0x6F70_737A // 'opsz'
    }
}

// MARK: - Font.Weight
private extension Font.Weight {
    /// Maps a `wght` value (100–900) to the nearest SwiftUI weight.
    init(wght: CGFloat) {
        switch wght {
        case ..<150: self = .ultraLight
        case ..<250: self = .thin
        case ..<350: self = .light
        case ..<450: self = .regular
        case ..<550: self = .medium
        case ..<650: self = .semibold
        case ..<750: self = .bold
        case ..<850: self = .heavy
        default: self = .black
        }
    }
}

// MARK: - Previews
#Preview("Type scale") {
    ScrollView {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(AppTextStyle.allCases, id: \.self) { style in
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(style)")
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                    Text(style.usesTabularDigits ? "1,240 kg · 52m" : "Push Day · 6 exercises")
                        .appFont(style)
                        .foregroundStyle(.textPrimary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }
    .background(Color.appBackground)
}
