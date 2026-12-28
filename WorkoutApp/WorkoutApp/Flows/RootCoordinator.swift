//
//  RootCoordinator.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.04.2023.
//

import Foundation
import SwiftUI

enum RootFlow {
    case loading
    case welcome
    case healthKitAuthorization
    case main
}

// MARK: - RootCoordinatorView
/// Decides what the app opens with. Nothing here needs an account: signing in is optional, on the Account
/// screen.
struct RootCoordinatorView: View {

    // MARK: - Properties
    @Environment(\.dependencyContainer) private var dependencyContainer
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

    @State private var currentFlow: RootFlow = .loading

    // MARK: - Body
    var body: some View {
        Group {
            switch currentFlow {
            case .loading:
                LoadingView()
            case .welcome:
                WelcomeView {
                    hasSeenWelcome = true
                    currentFlow = .healthKitAuthorization
                }
            case .healthKitAuthorization:
                HealthKitAuthorizationWrapper(
                    healthKitManager: dependencyContainer.healthKitManager,
                    onFinished: {
                        currentFlow = .main
                    }
                )
            case .main:
                MainCoordinatorView(dependencyContainer: dependencyContainer)
            }
        }
        .task {
            await chooseFirstFlow()
        }
    }

    // MARK: - Private Methods
    private func chooseFirstFlow() async {
        guard currentFlow == .loading else { return }
        if await Self.isAuthorizedToShare(dependencyContainer.healthKitManager) {
            currentFlow = .main
        } else {
            currentFlow = hasSeenWelcome ? .healthKitAuthorization : .welcome
        }
    }

    /// Off the main thread: Health answers from another process, and the screen would stay black until it does.
    @concurrent
    nonisolated private static func isAuthorizedToShare(_ healthKitManager: any HealthKitManagerProtocol) async -> Bool {
        healthKitManager.isAuthorizedToShare()
    }
}

// MARK: - LoadingView
private struct LoadingView: View {
    var body: some View {
        ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.appBackground)
    }
}

// MARK: - HealthKitAuthorizationWrapper
private struct HealthKitAuthorizationWrapper: View {
    let healthKitManager: any HealthKitManagerProtocol
    let onFinished: () -> Void
    @State private var viewModel: HealthKitAuthorization.ContentView.ViewModel

    init(healthKitManager: any HealthKitManagerProtocol, onFinished: @escaping () -> Void) {
        self.healthKitManager = healthKitManager
        self.onFinished = onFinished
        self._viewModel = State(initialValue: HealthKitAuthorization.ContentView.ViewModel(healthKitManager: healthKitManager))
    }

    var body: some View {
        HealthKitAuthorization.ContentView(viewModel: viewModel)
            .onAppear {
                viewModel.onFinished = onFinished
            }
    }
}
