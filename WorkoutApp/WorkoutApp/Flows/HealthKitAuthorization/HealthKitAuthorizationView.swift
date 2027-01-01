//
//  HealthKitAuthorizationView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.05.2023.
//

import SwiftUI

struct HealthKitAuthorization {

    struct ContentView: View {

        // MARK: - Properties
        @State private var viewModel: ViewModel
        @Environment(\.scenePhase) private var scenePhase

        // MARK: - Initializers
        init(viewModel: ViewModel) {
            self._viewModel = State(initialValue: viewModel)
        }

        // MARK: - Body
        var body: some View {
            IntroScreenLayout(
                systemImage: "heart.fill",
                title: "Allow access to Apple Health",
                message: "\(Constants.appName) doesn't have permission to access your workout data. Please give permission in order to keep using the app."
            ) {
                Buttons.Filled(
                    title: "Authorize",
                    isLoading: viewModel.isLoading
                ) {
                    viewModel.authorize()
                }
            }
            .onAppear {
                viewModel.checkAuthorizationStatus()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    viewModel.checkAuthorizationStatus()
                }
            }
        }
    }
}

#Preview {
    HealthKitAuthorization.ContentView(viewModel: .init(healthKitManager: MockedHealthKitManager(), onFinished: {}))
}
