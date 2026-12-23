//
//  WKInterfaceDevice+SmallScreen.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 23.12.2026.
//

import WatchKit

extension WKInterfaceDevice {
    /// 40 mm and smaller, where the streak and the dragon make room for what a screen is for.
    var hasSmallScreen: Bool {
        screenBounds.height < 205
    }
}
