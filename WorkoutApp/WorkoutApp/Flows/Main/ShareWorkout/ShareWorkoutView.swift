//
//  ShareWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import SwiftUI

// MARK: - ShareWorkoutView
/// The card as it will be shared, and the button that opens the share sheet.
struct ShareWorkoutView: View {

    // MARK: - Properties
    @State private var viewModel: ShareWorkoutViewModel

    // MARK: - Initializers
    init(viewModel: ShareWorkoutViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        VStack(spacing: 0) {
            WorkoutSheetHeaderView(title: "Share workout", onClose: viewModel.handleCloseTapped)

            ShareCardPreviewView(card: viewModel.card, accessibilityLabel: viewModel.content.accessibilityLabel)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            ShareCardButton(card: viewModel.card)
                .frame(maxWidth: 480)
                .padding(EdgeInsets(top: 16, leading: 20, bottom: 8, trailing: 20))
        }
        .presentationBackground(Color.surface)
        .task {
            await viewModel.loadCard()
        }
    }
}

// MARK: - ShareCardPreviewView
private struct ShareCardPreviewView: View {
    let card: ShareWorkoutViewModel.CardState
    let accessibilityLabel: String

    var body: some View {
        switch card {
        case .loading:
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.appBackground)
                .aspectRatio(SharePosterView.size, contentMode: .fit)
                .overlay {
                    ActivityIndicator(color: .textSecondary)
                }
                .accessibilityElement()
                .accessibilityLabel("Making your card")
        case .ready(let card):
            Image(uiImage: card.uiImage)
                .resizable()
                .scaledToFit()
                .clipShape(.rect(cornerRadius: 22))
                .accessibilityLabel(accessibilityLabel)
        case .failed:
            Text("The card couldn't be made. Close this and try again.")
                .appFont(.body)
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - ShareCardButton
private struct ShareCardButton: View {
    let card: ShareWorkoutViewModel.CardState

    var body: some View {
        if case .ready(let card) = card {
            ShareLink(item: card, preview: SharePreview(card.title, image: Image(uiImage: card.uiImage))) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .padding(.vertical, 8)
            }
            .buttonStyle(.filled)
        } else {
            Button("Share", systemImage: "square.and.arrow.up") {}
                .buttonStyle(.filled)
                .disabled(true)
        }
    }
}

// MARK: - Previews
#Preview("Card") {
    let stats = WorkoutStats(sessions: WorkoutSession.mockedHistory)
    if let session = stats.sessions.last(where: \.isShareable),
       let content = ShareCardContent(session: session, stats: stats, outfit: DragonOutfit()) {
        ShareWorkoutView(viewModel: ShareWorkoutViewModel(content: content, onClose: {}))
    }
}
