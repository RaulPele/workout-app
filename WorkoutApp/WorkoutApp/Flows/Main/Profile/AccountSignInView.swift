//
//  AccountSignInView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 23.12.2026.
//

import AuthenticationServices
import SwiftUI

// MARK: - AccountSignInView
/// Sign in with Apple on the Account screen, for anyone who wants an account.
struct AccountSignInView: View {

    // MARK: - Properties
    let isLoading: Bool
    let onRequest: (ASAuthorizationAppleIDRequest) -> Void
    let onCompletion: (Result<ASAuthorization, Error>) -> Void

    // MARK: - Body
    var body: some View {
        SignInWithAppleButton(.signIn, onRequest: onRequest, onCompletion: onCompletion)
            // The app is dark-only, so Apple's white button style applies.
            .signInWithAppleButtonStyle(.white)
            .frame(height: 54)
            .clipShape(.capsule)
            .disabled(isLoading)
            .overlay {
                if isLoading {
                    // Covers the label with the button's own white, under a spinner in its black ink.
                    ProgressView()
                        .tint(.black)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.white, in: .capsule)
                }
            }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        AccountSignInView(isLoading: false, onRequest: { _ in }, onCompletion: { _ in })
        AccountSignInView(isLoading: true, onRequest: { _ in }, onCompletion: { _ in })
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
