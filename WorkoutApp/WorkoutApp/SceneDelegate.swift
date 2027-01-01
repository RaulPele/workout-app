//
//  SceneDelegate.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import HealthKitUI
import UIKit

// MARK: - SceneDelegate
/// For the system's word that the app crashed during a workout, and for coming to the front. The window is
/// SwiftUI's.
final class SceneDelegate: NSObject, UIWindowSceneDelegate {

    // MARK: - Properties
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: SceneDelegate.self)
    )

    // MARK: - UIWindowSceneDelegate
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard connectionOptions.shouldHandleActiveWorkoutRecovery else { return }
        logger.info("The system says there's a workout to recover")
        AppDelegate.current?.recoverWorkout()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        AppDelegate.current?.dependencyContainer.watchWorkout.forgetIfAbandoned()
    }
}
