//
//  SharePosterView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import SwiftUI

// MARK: - SharePosterView
/// The Poster card: the dragon large on the app's dark background, over the workout and its
/// numbers. It's drawn into an image, so its size and its fonts are fixed: the image shouldn't
/// depend on the text size of whoever shares it.
struct SharePosterView: View {

    // MARK: - Properties
    let content: ShareCardContent
    /// `nil` when it couldn't be taken. A still picture stands in for it.
    let picture: CGImage?

    static let size = CGSize(width: 540, height: 675)

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            PosterHeaderView(appName: content.appName, streakText: content.streakText)

            PosterDragonView(content: content, picture: picture)

            VStack(alignment: .leading, spacing: 4) {
                PosterTitleView(title: content.workoutName)

                Text(content.dateText)
                    .font(.system(size: 18))
                    .foregroundStyle(.textSecondary)
            }

            if let news = content.news {
                PosterNewsView(news: news)
            }

            PosterStatsView(stats: content.stats)
        }
        .foregroundStyle(.textPrimary)
        .padding(.horizontal, 36)
        .padding(.top, 30)
        .padding(.bottom, 32)
        .frame(width: Self.size.width, height: Self.size.height)
        .background(alignment: .top) {
            EllipticalGradient(colors: [content.dragon.heat.color.opacity(0.36), content.dragon.heat.color.opacity(0)])
                .frame(width: 600, height: 560)
                .offset(y: -50)
        }
        .background(Color.appBackground)
        .clipped()
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .large)
        .environment(\.legibilityWeight, .regular)
    }
}

// MARK: - PosterHeaderView
private struct PosterHeaderView: View {
    let appName: String
    let streakText: String?

    var body: some View {
        HStack(spacing: 16) {
            Text(appName)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let streakText {
                Label(streakText, systemImage: "flame.fill")
                    .labelStyle(.titleAndIcon)
                    .foregroundStyle(.accent)
            }
        }
        .font(.system(size: 18, weight: .semibold))
        .lineLimit(1)
    }
}

// MARK: - PosterDragonView
/// He gets all the room the text leaves.
private struct PosterDragonView: View {
    let content: ShareCardContent
    let picture: CGImage?

    var body: some View {
        Group {
            if let picture {
                Image(decorative: picture, scale: DragonSnapshot.scale)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .offset(x: content.pose.centering)
            } else {
                DragonStillView(stage: content.dragon.stage, clothing: content.dragon.outfit.mainClothing)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

// MARK: - PosterTitleView
/// As large as its length allows, over two lines when it has to be.
private struct PosterTitleView: View {
    let title: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            text(size: 64)
                .lineLimit(1)

            text(size: 52)
                .lineLimit(1)

            text(size: 42)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
        }
    }

    private func text(size: CGFloat) -> some View {
        Text(title)
            .font(.bricolageGrotesque(size: size, weight: 800))
            .tracking(size * -0.02)
    }
}

// MARK: - PosterNewsView
/// A long exercise name is cut short, never the set.
private struct PosterNewsView: View {
    let news: ShareCardNews

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: news.systemImage)
                .foregroundStyle(.textAccent)

            Text(news.label)
                .foregroundStyle(.textAccent)
                .fixedSize()

            if let title = news.title {
                HStack(spacing: 0) {
                    Text(title)

                    if let detail = news.detail {
                        Text(" · \(detail)")
                            .fixedSize()
                    }
                }
            }
        }
        .font(.system(size: 19, weight: .semibold))
        .lineLimit(1)
    }
}

// MARK: - PosterStatsView
private struct PosterStatsView: View {
    let stats: [StatItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Rectangle()
                .fill(Color.border)
                .frame(height: 1)

            HStack(spacing: 44) {
                ForEach(stats) { stat in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stat.value ?? "–")
                            .font(.bricolageGrotesque(size: 34, weight: 600).monospacedDigit())

                        Text(stat.label)
                            .font(.system(size: 16))
                            .foregroundStyle(.textSecondary)
                    }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
    }
}

// MARK: - DragonPose
private extension DragonPose {
    /// Moves the picture so that his body is in the middle, not him and his fire together.
    var centering: CGFloat {
        switch self {
        case .flex: 10
        case .flexWithFire: -22
        case .flightWithFire: 12
        case .fireball, .grown: 0
        }
    }
}
