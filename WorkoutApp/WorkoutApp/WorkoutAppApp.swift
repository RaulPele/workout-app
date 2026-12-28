//
//  WorkoutAppApp.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.03.2023.
//

import SwiftUI

@main
struct WorkoutAppApp: App {

    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        WindowGroup {
            RootCoordinatorView()
                .environment(\.dependencyContainer, appDelegate.dependencyContainer)
        }
    }
}
