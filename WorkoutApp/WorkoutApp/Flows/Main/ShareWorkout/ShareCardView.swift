//
//  ShareCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - ShareCardView
/// A card in one of its styles. It's drawn into an image, so its size and its fonts are fixed: the
/// image shouldn't depend on the text size of whoever shares it.
struct ShareCardView: View {

    // MARK: - Properties
    let style: ShareCardStyle
    let content: ShareCardContent
    /// The dragon in the style's pose. `nil` when it couldn't be taken: a still picture stands in.
    let picture: CGImage?

    static let size = CGSize(width: 540, height: 675)

    // MARK: - Body
    var body: some View {
        Group {
            switch style {
            case .poster: SharePosterView(content: content, picture: picture)
            case .fireball: ShareFireballView(content: content, picture: picture)
            case .collectorCard: ShareCollectorCardView(content: content, picture: picture)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .clipped()
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .large)
        .environment(\.legibilityWeight, .regular)
    }
}
