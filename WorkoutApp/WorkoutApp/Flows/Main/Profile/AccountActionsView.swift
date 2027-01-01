//
//  AccountActionsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 23.12.2026.
//

import AuthenticationServices
import SwiftUI

// MARK: - AccountActionsView
/// The Account screen's buttons: Sign in with Apple, or Sign out and Delete account.
struct AccountActionsView: View {

    // MARK: - Properties
    let viewModel: Profile.ContentView.ViewModel

    @Environment(\.authorizationController) private var authorizationController
    @State private var isConfirmingSignOut = false
    @State private var isConfirmingDeletion = false

    // MARK: - Body
    var body: some View {
        VStack(spacing: 14) {
            if viewModel.currentUser == nil {
                AccountSignInView(
                    isLoading: viewModel.activity == .signingIn,
                    onRequest: viewModel.prepareSignIn,
                    onCompletion: viewModel.completeSignIn
                )
            } else {
                Buttons.Filled(
                    title: "Sign out",
                    backgroundColor: .surface,
                    foregroundColor: .textPrimary,
                    borderColor: .border,
                    cornerRadius: CardStyle.compactCornerRadius,
                    isLoading: viewModel.activity == .signingOut
                ) {
                    isConfirmingSignOut = true
                }

                Buttons.Filled(
                    title: "Delete account",
                    backgroundColor: .surface,
                    foregroundColor: .danger,
                    borderColor: .border,
                    cornerRadius: CardStyle.compactCornerRadius,
                    isLoading: viewModel.activity == .deleting
                ) {
                    isConfirmingDeletion = true
                }
            }
        }
        .disabled(viewModel.activity != nil)
        .alert("Sign out of \(Constants.appName)?", isPresented: $isConfirmingSignOut) {
            Button("Sign out", role: .destructive) { viewModel.signOut() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your workouts stay on this iPhone.")
        }
        .alert("Delete your account?", isPresented: $isConfirmingDeletion) {
            Button("Delete account", role: .destructive) {
                viewModel.deleteAccount { [authorizationController] request in
                    try await authorizationController.performRequest(request)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Apple asks you to confirm first. Your workouts stay on this iPhone and in Apple Health.")
        }
    }
}
