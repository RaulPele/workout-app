//
//  FittingScrollView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - FittingScrollView
/// A screen meant to be read in one glance. Shows the first of its variants that fits the height, and
/// scrolls the first one when none does, such as at large text sizes, so nothing is ever cut off.
///
/// It also uses most of the height watchOS keeps free at the bottom, a sixth of a 40 mm screen, and
/// stops just above the page dots.
struct FittingScrollView<Variant: Hashable, Content: View>: View {

    // MARK: - Properties
    /// From the fullest to the tightest.
    let variants: [Variant]
    @ViewBuilder let content: (Variant) -> Content

    /// How much of the free height at the bottom to use.
    private let bottomShare = 0.7

    // MARK: - Body
    var body: some View {
        // `onGeometryChange` would report the free height one layout late, and the first layout would
        // pick the wrong variant.
        GeometryReader { geometry in
            ViewThatFits(in: .vertical) {
                ForEach(variants, id: \.self) { variant in
                    content(variant)
                }

                if let fullest = variants.first {
                    ScrollView {
                        content(fullest)
                    }
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height + bottomShare * geometry.safeAreaInsets.bottom
            )
        }
    }
}

// MARK: - Single Variant
extension FittingScrollView where Variant == Bool {
    init(@ViewBuilder content: @escaping () -> Content) {
        self.init(variants: [true]) { _ in content() }
    }
}
