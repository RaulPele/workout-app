//
//  ShareFireballView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - ShareFireballView
/// The Fireball card: the weight lifted in huge numbers on yellow, or the sets when there was no
/// weight, and the dragon breathing a fireball under it.
struct ShareFireballView: View {

    // MARK: - Properties
    let content: ShareCardContent
    let picture: CGImage?

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FireballHeaderView(dateText: content.dateText, appName: content.appName)
                .padding(.horizontal, 36)
                .padding(.bottom, 14)

            FireballHeadlineView(headline: FireballHeadline(content: content))
                .padding(.leading, 34)
                .padding(.trailing, 30)

            HStack(alignment: .bottom, spacing: 24) {
                ShareCardDragonView(dragon: content.dragon, pose: .fireball, picture: picture)

                FireballFactsView(content: content)
                    .frame(width: 156, alignment: .leading)
                    .padding(.bottom, 16)
            }
            .padding(.leading, 8)
            .padding(.trailing, 20)
        }
        .foregroundStyle(Self.ink)
        .padding(.top, 30)
        .padding(.bottom, 18)
        .background(Self.yellow)
    }

    // MARK: - Private
    private static let yellow = Color(red: 1, green: 0.788, blue: 0.29)
    private static let ink = Color.textOnAccent
}

// MARK: - FireballHeadline
/// The workout's name and its one big number.
private struct FireballHeadline {
    let workoutName: String
    /// "6,420"
    let number: String
    /// "kilograms lifted"
    let unit: String

    init(content: ShareCardContent) {
        workoutName = content.workoutName
        if let volume = content.volume {
            number = volume.rounded().formatted(.number.precision(.fractionLength(0)))
            unit = "kilograms lifted"
        } else {
            number = content.setCount.formatted()
            unit = content.setCount == 1 ? "set done" : "sets done"
        }
    }
}

// MARK: - FireballHeaderView
private struct FireballHeaderView: View {
    let dateText: String
    let appName: String

    var body: some View {
        HStack(spacing: 16) {
            Text(dateText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(appName)
        }
        .font(.system(size: 18, weight: .semibold))
        .lineLimit(1)
    }
}

// MARK: - FireballHeadlineView
private struct FireballHeadlineView: View {
    let headline: FireballHeadline

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                title(size: 44)
                    .lineLimit(1)

                title(size: 32)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }

            FireballNumberView(number: headline.number)

            Text(headline.unit)
                .font(.bricolageGrotesque(size: 30, weight: 800))
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func title(size: CGFloat) -> some View {
        Text(headline.workoutName)
            .font(.bricolageGrotesque(size: size, weight: 800))
            .tracking(size * -0.02)
    }
}

// MARK: - FireballNumberView
/// As large as it fits, and set tight: digits don't need the room a line of text keeps above and
/// below.
private struct FireballNumberView: View {
    let number: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach([166, 140, 112, 88], id: \.self) { size in
                Text(number)
                    .font(.bricolageGrotesque(size: size, weight: 800).monospacedDigit())
                    .tracking(size * -0.035)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(height: size * 0.88)
            }
        }
        // The digits' own margin would push them in from the text around them.
        .padding(.leading, -6)
    }
}

// MARK: - FireballFactsView
/// The news and the other numbers, next to the dragon.
private struct FireballFactsView: View {
    let content: ShareCardContent

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let news = content.news {
                FireballNewsView(news: news)
            }

            ViewThatFits(in: .horizontal) {
                ForEach([32, 27, 22], id: \.self) { size in
                    FireballNumbersView(facts: facts, size: size)
                }
            }
        }
    }

    private var facts: [FireballFact] {
        [
            content.durationText.map { FireballFact(value: $0, label: "long") },
            // They're already the big number of a workout without weights.
            content.volume.map { _ in
                FireballFact(value: content.setCount.formatted(), label: content.setCount == 1 ? "set" : "sets")
            },
            content.streakLength.map { FireballFact(value: $0.formatted(), label: "day streak") }
        ].compactMap(\.self)
    }
}

// MARK: - FireballFact
/// "18 sets"
private struct FireballFact: Identifiable {
    let value: String
    let label: String

    var id: String { label }
}

// MARK: - FireballNumbersView
private struct FireballNumbersView: View {
    let facts: [FireballFact]
    let size: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(facts) { fact in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(fact.value)
                        .font(.bricolageGrotesque(size: size, weight: 800).monospacedDigit())

                    Text(fact.label)
                        .font(.system(size: 17, weight: .medium))
                }
                .lineLimit(1)
            }
        }
    }
}

// MARK: - FireballNewsView
private struct FireballNewsView: View {
    let news: ShareCardNews

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(news.label)
                .fontWeight(news.title == nil ? .semibold : .medium)

            if let title = news.title {
                Text(title)
                    .lineLimit(3)

                if let detail = news.detail {
                    Text(detail)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .font(.system(size: 17, weight: .semibold))
    }
}
