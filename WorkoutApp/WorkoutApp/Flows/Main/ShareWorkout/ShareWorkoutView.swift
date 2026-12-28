//
//  ShareWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import SwiftUI

// MARK: - ShareWorkoutView
/// The cards as they will be shared, one per style to swipe through, and the button that opens the
/// share sheet with the one in the middle.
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

            VStack(spacing: 20) {
                ShareCardPagerView(viewModel: viewModel)

                ShareStylePickerView(style: viewModel.selectedStyle, onMove: viewModel.showCard)
            }
            .frame(maxHeight: .infinity)

            ShareCardButton(card: viewModel.card(in: viewModel.selectedStyle))
                .frame(maxWidth: 480)
                .padding(EdgeInsets(top: 16, leading: 20, bottom: 8, trailing: 20))
        }
        .presentationBackground(Color.surface)
        .sensoryFeedback(.selection, trigger: viewModel.selectedStyle)
        .task {
            await viewModel.loadCards()
        }
    }
}

// MARK: - ShareCardPagerView
/// The cards side by side. The ones next to the middle show at the edges, so it's clear there are
/// more.
private struct ShareCardPagerView: View {
    @Bindable var viewModel: ShareWorkoutViewModel

    @State private var size = CGSize.zero

    var body: some View {
        Color.clear
            .frame(maxHeight: size.width > 0 ? largestCardSize.height : .infinity)
            .onGeometryChange(for: CGSize.self) { geometry in
                geometry.size
            } action: { size in
                self.size = size
            }
            .overlay {
                // Without a size it would start at the first card, whichever one it's told to show.
                if size.width > 0 {
                    cards
                }
            }
    }

    // MARK: - Private
    private var cards: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 14) {
                    ForEach(ShareCardStyle.allCases) { style in
                        ShareCardPreviewView(
                            card: viewModel.card(in: style),
                            accessibilityLabel: "\(style.title). \(viewModel.content.accessibilityLabel)"
                        )
                        .frame(width: cardSize.width, height: cardSize.height)
                        .accessibilityHidden(style != viewModel.selectedStyle)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, max(0, (size.width - cardSize.width) / 2), for: .scrollContent)
            .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
            .scrollPosition(id: $viewModel.scrolledStyle, anchor: .center)
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            // The scroll view doesn't move to its first position by itself.
            .onAppear {
                proxy.scrollTo(viewModel.selectedStyle, anchor: .center)
            }
            // Turning the iPhone changes the cards' size.
            .onChange(of: cardSize) {
                proxy.scrollTo(viewModel.selectedStyle, anchor: .center)
            }
        }
    }

    /// With 40 points left at the sides for the cards next to it.
    private var largestCardSize: CGSize {
        let width = max(0, size.width - 80)
        return CGSize(width: width, height: width / Self.ratio)
    }

    private var cardSize: CGSize {
        let height = min(size.height, largestCardSize.height)
        return CGSize(width: height * Self.ratio, height: height)
    }

    private static let ratio = ShareCardView.size.width / ShareCardView.size.height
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
                .overlay {
                    ActivityIndicator(color: .textSecondary)
                }
                .accessibilityElement()
                .accessibilityLabel("Making your card")
        case .ready(let card):
            Image(uiImage: card.uiImage)
                .resizable()
                .clipShape(.rect(cornerRadius: 22))
                .accessibilityLabel(accessibilityLabel)
        case .failed:
            Text("The card couldn't be made. Close this and try again.")
                .appFont(.body)
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - ShareStylePickerView
/// The style's name and a dot for each card. VoiceOver swipes up and down on it to change the card.
private struct ShareStylePickerView: View {
    let style: ShareCardStyle
    let onMove: (Int) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text(style.title)
                .appFont(.headline)
                .foregroundStyle(.textPrimary)

            HStack(spacing: 8) {
                ForEach(ShareCardStyle.allCases) { other in
                    Circle()
                        .fill(other == style ? Color.accent : Color.borderDashed)
                        .frame(width: 8, height: 8)
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Card style")
        .accessibilityValue(style.title)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onMove(1)
            case .decrement: onMove(-1)
            @unknown default: break
            }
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
