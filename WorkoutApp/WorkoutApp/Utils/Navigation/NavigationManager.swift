//
//  NavigationManager.swift
//  WorkoutApp
//
//  Created by Raul Pele on [Date]
//

import SwiftUI

/// Protocol defining navigation operations for managing navigation paths
protocol NavigationManagerProtocol {
    var path: NavigationPath { get set }
    
    func push<Route: Hashable>(_ route: Route)
    func pop()
    func popToRoot()
}

/// Base navigation manager class that holds NavigationPath state
@Observable
class NavigationManager: NavigationManagerProtocol {
    var path = NavigationPath()
    
    func push<Route: Hashable>(_ route: Route) {
        path.append(route)
    }
    
    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
}

/// Navigation manager for the Home tab: Home and the dragon's screen
@Observable
class HomeNavigationManager: NavigationManager {}

/// Navigation manager for the Progress tab: Progress, the Sessions list, Session detail and
/// Exercise detail
@Observable
class WorkoutSessionsNavigationManager: NavigationManager {
    #if os(iOS)
    /// Opens Session detail in place of whatever was open in this stack. iOS only, like
    /// `WorkoutRoute`: the Watch app compiles this file too.
    func showSession(_ session: WorkoutSession) {
        popToRoot()
        push(WorkoutRoute(workout: session))
    }
    #endif
}

/// Navigation manager for Workout Templates tab
@Observable
class WorkoutTemplatesNavigationManager: NavigationManager {}

/// Navigation manager for Exercises tab
@Observable
class ExercisesNavigationManager: NavigationManager {}

/// Navigation manager for Profile (shown as a sheet from the Workouts tab)
@Observable
class ProfileNavigationManager: NavigationManager {}

