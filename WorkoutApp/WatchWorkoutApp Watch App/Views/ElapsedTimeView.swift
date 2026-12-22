//
//  ElapsedTimeView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 11.05.2023.
//

import SwiftUI

// MARK: - ElapsedTimeView
/// How long the workout has run, such as "07:12". Minutes keep counting past an hour. Hundredths come
/// after it in smaller digits, so the rest stays put when they go away in Always On.
struct ElapsedTimeView: View {

    // MARK: - Properties
    let elapsedTime: TimeInterval
    let style: AppTextStyle
    var showsHundredths = false

    private var minutesAndSeconds: String {
        text(fractionalDigits: 0)
    }

    /// The decimal separator and two digits.
    private var hundredths: Substring {
        text(fractionalDigits: 2).dropFirst(minutesAndSeconds.count)
    }

    // MARK: - Body
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(minutesAndSeconds)
                .appFont(style)

            if showsHundredths {
                Text(hundredths)
                    .appFont(.stat)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Elapsed time")
        .accessibilityValue(elapsedTime.spokenDuration)
        .accessibilityAddTraits(.updatesFrequently)
    }

    // MARK: - Private Methods
    private func text(fractionalDigits: Int) -> String {
        Duration.seconds(elapsedTime).formatted(
            .time(
                pattern: .minuteSecond(
                    padMinuteToLength: 2,
                    fractionalSecondsLength: fractionalDigits,
                    roundFractionalSeconds: .down
                )
            )
        )
    }
}

// MARK: - Previews
#Preview {
    VStack {
        ElapsedTimeView(elapsedTime: 432.48, style: .display, showsHundredths: true)
        ElapsedTimeView(elapsedTime: 4032, style: .stat)
    }
}
