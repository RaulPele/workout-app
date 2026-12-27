//
//  ShareCardImage.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import CoreTransferable
import SwiftUI
import UIKit

// MARK: - ShareCardImage
/// A finished card, 1080 × 1350 pixels. It becomes a PNG once it's shared.
struct ShareCardImage: Transferable {

    // MARK: - ExportError
    enum ExportError: Error {
        case noData
    }

    // MARK: - Properties
    let title: String
    let uiImage: UIImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { card in
            guard let data = card.uiImage.pngData() else { throw ExportError.noData }
            return data
        }
        .suggestedFileName { "\($0.title).png" }
    }

    // MARK: - Initializers
    /// `nil` when the card can't be drawn.
    @MainActor
    init?(content: ShareCardContent, picture: CGImage?) {
        let renderer = ImageRenderer(content: SharePosterView(content: content, picture: picture))
        renderer.scale = 2
        renderer.isOpaque = true
        guard let uiImage = renderer.uiImage else { return nil }
        self.title = content.workoutName
        self.uiImage = uiImage
    }
}
