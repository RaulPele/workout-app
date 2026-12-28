//
//  ShareCollectorCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - ShareCollectorCardView
/// The Collector card: a trading card with the dragon in front of a volcano at dusk, over a panel
/// with the workout's news and numbers.
struct ShareCollectorCardView: View {

    // MARK: - Properties
    let content: ShareCardContent
    let picture: CGImage?

    // MARK: - Body
    var body: some View {
        VStack(spacing: 12) {
            CollectorHeaderView(workoutName: content.workoutName, streakLength: content.streakLength)

            ShareCardDragonView(dragon: content.dragon, pose: content.pose, picture: picture)
                .padding(.top, 14)
                .padding(.bottom, 16)
                .background(VolcanoSceneView())
                .clipShape(.rect(cornerRadius: 16))

            HStack(spacing: 16) {
                Text(content.dragon.stage.cardTitle)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(content.dateText)
                    .fixedSize()
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(CollectorPalette.caption)
            .lineLimit(1)

            CollectorPanelView(news: content.news, stats: content.stats)

            Text(content.appName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(CollectorPalette.caption)
                .lineLimit(1)
        }
        .foregroundStyle(CollectorPalette.ink)
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(Color.accent, in: .rect(cornerRadius: 30))
        .padding(24)
        .background(Color.appBackground)
    }
}

// MARK: - CollectorPalette
private enum CollectorPalette {
    static let ink = Color.textOnAccent
    static let caption = Color(red: 0.29, green: 0.118, blue: 0.024)
    static let icon = Color(red: 0.541, green: 0.227, blue: 0.047)
    static let panel = Color(red: 1, green: 0.89, blue: 0.78)
    static let line = Color(red: 0.91, green: 0.718, blue: 0.549)
    static let label = Color(red: 0.42, green: 0.227, blue: 0.11)
}

// MARK: - CollectorHeaderView
private struct CollectorHeaderView: View {
    let workoutName: String
    let streakLength: Int?

    var body: some View {
        HStack(spacing: 16) {
            ViewThatFits(in: .horizontal) {
                title(size: 40)
                    .lineLimit(1)

                title(size: 28)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let streakLength {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(CollectorPalette.icon)

                    Text(streakLength.formatted())
                        .font(.bricolageGrotesque(size: 30, weight: 800))

                    Text("days")
                        .font(.system(size: 16, weight: .semibold))
                }
                .fixedSize()
            }
        }
    }

    private func title(size: CGFloat) -> some View {
        Text(workoutName)
            .font(.bricolageGrotesque(size: size, weight: 800))
            .tracking(size * -0.02)
    }
}

// MARK: - CollectorPanelView
private struct CollectorPanelView: View {
    let news: ShareCardNews?
    let stats: [StatItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let news {
                CollectorNewsView(news: news)

                Rectangle()
                    .fill(CollectorPalette.line)
                    .frame(height: 1)
            }

            HStack(spacing: 0) {
                ForEach(stats) { stat in
                    if stat.id != stats.first?.id {
                        // Three stats spread out over the panel, two stay together.
                        Spacer(minLength: 16)
                            .frame(maxWidth: stats.count > 2 ? .infinity : 56)
                    }

                    VStack(alignment: .leading, spacing: 0) {
                        Text(stat.value ?? "–")
                            .font(.bricolageGrotesque(size: 28, weight: 800).monospacedDigit())

                        Text(stat.label)
                            .font(.system(size: 15))
                            .foregroundStyle(CollectorPalette.label)
                    }
                    .fixedSize()
                }
            }
            .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CollectorPalette.panel, in: .rect(cornerRadius: 16))
    }
}

// MARK: - CollectorNewsView
/// "New best: Bench Press" on the left, "82.5 kg × 5" on the right.
private struct CollectorNewsView: View {
    let news: ShareCardNews

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: news.systemImage)
                .foregroundStyle(CollectorPalette.icon)

            Text(label)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let value {
                Text(value)
                    .font(.bricolageGrotesque(size: 20, weight: 800).monospacedDigit())
                    .fixedSize()
            }
        }
        .font(.system(size: 18, weight: .semibold))
        .lineLimit(1)
    }

    private var label: String {
        guard let title = news.title, news.detail != nil else { return news.label }
        return "\(news.label): \(title)"
    }

    private var value: String? {
        news.detail ?? news.title
    }
}

// MARK: - VolcanoSceneView
/// Mountains in front of a setting sun. It fills its space, cut off evenly on the sides that stick out.
private struct VolcanoSceneView: View {

    var body: some View {
        Canvas { context, size in
            let scale = max(size.width / Self.drawnSize.width, size.height / Self.drawnSize.height)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Self.sky))
            context.translateBy(
                x: (size.width - Self.drawnSize.width * scale) / 2,
                y: (size.height - Self.drawnSize.height * scale) / 2
            )
            context.scaleBy(x: scale, y: scale)
            context.fill(Self.circle(radius: 118), with: .color(Self.glow))
            context.fill(Self.circle(radius: 84), with: .color(Self.sun))
            context.fill(Self.mountains, with: .color(Self.rock))
            context.fill(Self.ground, with: .color(Self.lava))
        }
    }

    // MARK: - Private
    private static let drawnSize = CGSize(width: 444, height: 316)

    private static let sky = Color(red: 0.29, green: 0.125, blue: 0.212)
    private static let glow = Color(red: 0.478, green: 0.184, blue: 0.227)
    private static let sun = Color(red: 0.663, green: 0.267, blue: 0.227)
    private static let rock = Color(red: 0.2, green: 0.09, blue: 0.149)
    private static let lava = Color(red: 0.133, green: 0.063, blue: 0.102)

    private static func circle(radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: 222 - radius, y: 150 - radius, width: radius * 2, height: radius * 2))
    }

    private static let mountains = Path { path in
        path.addLines([
            CGPoint(x: 0, y: 316), CGPoint(x: 0, y: 214), CGPoint(x: 66, y: 140), CGPoint(x: 102, y: 178),
            CGPoint(x: 146, y: 122), CGPoint(x: 222, y: 220), CGPoint(x: 282, y: 136), CGPoint(x: 322, y: 180),
            CGPoint(x: 364, y: 122), CGPoint(x: 444, y: 218), CGPoint(x: 444, y: 316)
        ])
        path.closeSubpath()
    }

    private static let ground = Path { path in
        path.move(to: CGPoint(x: 0, y: 268))
        path.addCurve(
            to: CGPoint(x: 222, y: 260),
            control1: CGPoint(x: 80, y: 242),
            control2: CGPoint(x: 150, y: 248)
        )
        path.addCurve(
            to: CGPoint(x: 444, y: 246),
            control1: CGPoint(x: 294, y: 272),
            control2: CGPoint(x: 372, y: 270)
        )
        path.addLine(to: CGPoint(x: 444, y: 316))
        path.addLine(to: CGPoint(x: 0, y: 316))
        path.closeSubpath()
    }
}

// MARK: - DragonStage
private extension DragonStage {
    /// "Young" alone says little under a picture.
    var cardTitle: String {
        self == .young ? "Young dragon" : title
    }
}
