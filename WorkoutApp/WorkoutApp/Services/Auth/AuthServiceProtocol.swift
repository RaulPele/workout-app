//
//  AuthServiceProtocol.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.05.2026.
//

import AuthenticationServices
import Combine
import Foundation

// MARK: - Protocol
protocol AuthServiceProtocol {
    var authStatePublisher: AnyPublisher<AuthState, Never> { get }
    var currentUser: AuthUser? { get }

    /// Configure an Apple sign-in request: sets requested scopes and a fresh hashed nonce.
    /// The raw nonce is retained internally so `completeAppleSignIn` can verify the response.
    func prepareAppleSignInRequest(_ request: ASAuthorizationAppleIDRequest)

    /// Exchange the result of a `SignInWithAppleButton` completion for a Firebase session.
    func completeAppleSignIn(_ result: Result<ASAuthorization, Error>) async throws

    func signOut() async throws

    /// Deletes the account for good and withdraws the app's access to the Apple ID. Workouts aren't touched.
    /// Apple has to confirm it's the same person first: pass the credential of a request that went through
    /// `prepareAppleSignInRequest`.
    func deleteAccount(confirmedBy credential: ASAuthorizationAppleIDCredential) async throws

    /// Returns the current Firebase ID token, refreshing if needed. `nil` if signed out.
    func currentIDToken() async throws -> String?
}

// MARK: - AuthError
enum AuthError: LocalizedError {
    case notSignedIn
    case invalidCredential
    case missingNonce
    case missingIdentityToken

    var errorDescription: String? {
        switch self {
        case .notSignedIn:
            return "You are not signed in."
        case .invalidCredential:
            return "Apple returned an unexpected credential. Please try again."
        case .missingNonce:
            return "Sign-in is missing a security nonce. Please try again."
        case .missingIdentityToken:
            return "Apple did not return an identity token. Please try again."
        }
    }
}
