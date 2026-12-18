//
//  TemplateVolumeCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import SwiftUI

// MARK: - TemplateVolumeCardView
/// "Volume per session" on Workout detail: the latest session's volume, its change across the
/// last sessions and a line through them. With fewer than two sessions, a line of text says
/// when the trend starts.
struct TemplateVolumeCardView: View {

    // MARK: - Properties
    let summary: TemplateVolumeSummary

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let valueLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))

        VStack(alignment: .leading, spacing: 10) {
            CardHeaderView(title: "Volume per session", subtitle: summary.subtitle)

            if let latestValueText = summary.latestValueText {
                valueLayout {
                    Text(latestValueText)
                        .appFont(.stat)
                        .monospacedDigit()
                        .foregroundStyle(.textPrimary)
                        .contentTransition(.numericText())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel(summary.latestAccessibilityLabel ?? latestValueText)

                    if let change = summary.change {
                        StatChangeView(change: change)
                    }
                }
            }

            if summary.showsTrend {
                TemplateVolumeTrendView(summary: summary)
            } else if let message = summary.message {
                Text(message)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .animation(.snappy, value: summary)
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    let now = Date.now
    let calendar = Calendar.current
    let pushDay = SampleHistory.preview.templates[0]
    let sessions = SampleHistory.preview.sessions.filter { $0.workoutTemplate.id == pushDay.id }

    ScrollView {
        VStack(spacing: 14) {
            TemplateVolumeCardView(summary: TemplateVolumeSummary(sessions: sessions, now: now, calendar: calendar))
            TemplateVolumeCardView(summary: TemplateVolumeSummary(sessions: Array(sessions.prefix(3)), now: now, calendar: calendar))
            TemplateVolumeCardView(summary: TemplateVolumeSummary(sessions: Array(sessions.prefix(1)), now: now, calendar: calendar))
            TemplateVolumeCardView(summary: TemplateVolumeSummary(sessions: [], now: now, calendar: calendar))
        }
        .padding(20)
    }
    .background(Color.appBackground)
}
