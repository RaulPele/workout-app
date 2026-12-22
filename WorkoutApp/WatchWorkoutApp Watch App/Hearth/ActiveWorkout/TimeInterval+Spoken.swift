//
//  TimeInterval+Spoken.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

extension TimeInterval {

    /// A length of time as VoiceOver should say it, such as "1 minute, 24 seconds".
    var spokenDuration: String {
        Duration.seconds(rounded(.down))
            .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }
}
