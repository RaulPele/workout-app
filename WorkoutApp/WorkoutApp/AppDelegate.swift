//
//  AppDelegate.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import FirebaseCore
import UIKit

// MARK: - AppDelegate
/// Owns the app's dependencies, so a workout the app closed on is picked up as soon as it launches: before
/// there's a screen, and whether or not the user is signed in.
final class AppDelegate: NSObject, UIApplicationDelegate {

    // MARK: - Properties
    /// For `SceneDelegate`, which UIKit creates itself. `UIApplication.shared.delegate` is SwiftUI's own.
    private(set) static weak var current: AppDelegate?

    let dependencyContainer: any DependencyContainerProtocol

    // MARK: - Initializers
    override init() {
        FirebaseApp.configure()
        dependencyContainer = DependencyContainer.live()
        super.init()
        Self.current = self
    }

    // MARK: - UIApplicationDelegate
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Right away: iOS may have launched the app for a workout on the Watch.
        dependencyContainer.watchWorkout.startListening()
        // Every launch, because the system doesn't always say that there's a workout to recover.
        recoverWorkout()
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }

    /// The iPhone was locked, and Health data with it.
    func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) {
        dependencyContainer.liveWorkout.forgetHeartRate()
    }

    // MARK: - Public Methods
    func recoverWorkout() {
        Task {
            await dependencyContainer.liveWorkout.recoverActiveWorkout()
        }
    }
}
