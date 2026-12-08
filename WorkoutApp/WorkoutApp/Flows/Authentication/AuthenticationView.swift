//
//  AuthenticationView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 05.05.2026.
//

import AuthenticationServices
import SwiftUI

enum Authentication {

    struct ContentView: View {

        // MARK: - Properties
        let viewModel: ViewModel

        // MARK: - Body
        var body: some View {
            IntroScreenLayout(
                systemImage: "flame.fill",
                title: "Welcome to \(Constants.appName)",
                message: "Your training log for iPhone and Apple Watch.",
                caption: "Your workouts are saved to Apple Health."
            ) {
                VStack(alignment: .leading, spacing: 14) {
                    FeatureRowView(title: "Build your own workouts", systemImage: "dumbbell")
                    FeatureRowView(title: "Train from your Apple Watch", systemImage: "applewatch")
                    FeatureRowView(title: "Track every set and session", systemImage: "clock.arrow.circlepath")
                }
                .padding(.horizontal, 8)
            } footer: {
                SignInWithAppleButton(
                    .signIn,
                    onRequest: viewModel.handleAppleRequest,
                    onCompletion: viewModel.handleAppleCompletion
                )
                // The app is dark-only, so Apple's white button style applies.
                .signInWithAppleButtonStyle(.white)
                .frame(height: 54)
                .clipShape(.capsule)
                .disabled(viewModel.isLoading)
                .overlay {
                    if viewModel.isLoading {
                        // Covers the label with the button's own white, under a spinner in its
                        // black ink.
                        ProgressView()
                            .tint(.black)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(.white, in: .capsule)
                    }
                }
            }
            .alert(
                "Sign-In Failed",
                isPresented: errorAlertBinding,
                actions: { Button("OK") { viewModel.errorMessage = nil } },
                message: { Text(viewModel.errorMessage ?? "") }
            )
        }

        // MARK: - Helpers
        private var errorAlertBinding: Binding<Bool> {
            Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        }
    }
}

#Preview("Idle") {
    Authentication.ContentView(viewModel: .init(authService: MockAuthService()))
}

#Preview("Loading") {
    let viewModel = Authentication.ContentView.ViewModel(authService: MockAuthService())
    viewModel.isLoading = true
    return Authentication.ContentView(viewModel: viewModel)
}

#Preview("Error") {
    let viewModel = Authentication.ContentView.ViewModel(authService: MockAuthService())
    viewModel.errorMessage = "We couldn't sign you in. Please try again."
    return Authentication.ContentView(viewModel: viewModel)
}
