//
//  LoginViewModel.swift
//  papaBubaApp
//
//  Created by Vadim Bashurov on 04.09.2025.
//

import Foundation
import UIKit
import AuthenticationServices
import CryptoKit
import FirebaseAuth
import GoogleSignIn

@MainActor
final class LoginViewModel: ObservableObject {
    // UI state
    @Published var isLoading: Bool = false
    @Published var errorText: String?
    @Published var me: Me?

    // Apple nonce for replay protection
    private var currentNonce: String?

    // Where we store backend token
    private let accessTokenKey = "court360.accessToken"

    // MARK: - Google Sign-In
    func signInWithGoogle(presenting vc: UIViewController) async {
        do {
            isLoading = true

            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: vc)

            guard let idToken = result.user.idToken?.tokenString else { return  }
            let accessToken = result.user.accessToken.tokenString
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                           accessToken: accessToken)
            _ = try await Auth.auth().signIn(with: credential)

            try await finalizeBackendLogin()
        } catch {
            self.errorText = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Apple Sign-In (create request)
    func startApple(request: ASAuthorizationAppleIDRequest) {
        let nonce = randomNonceString()
        currentNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
    }

    // MARK: - Apple Sign-In (handle completion)
    func handleAppleCompletion(authorization: ASAuthorization) async {
        guard let appleID = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = appleID.identityToken,
              let idToken = String(data: tokenData, encoding: .utf8),
              let nonce = currentNonce else {
            self.errorText = "Apple token missing"
            return
        }

        do {
            isLoading = true
            let credential = OAuthProvider.credential(withProviderID: "apple.com",
                                                      idToken: idToken,
                                                      rawNonce: nonce)
            _ = try await Auth.auth().signIn(with: credential)
            try await finalizeBackendLogin()
        } catch {
            self.errorText = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Backend exchange (Firebase ID token -> accessToken)
    func finalizeBackendLogin() async throws {
        guard let user = Auth.auth().currentUser else {
            throw NSError(domain: "NoFirebaseUser", code: 0)
        }
        let idToken = try await user.getIDTokenResult(forcingRefresh: true).token
        let result = try await APIClient.shared.firebaseLogin(idToken: idToken)
        try Keychain.set(token: result.accessToken, for: accessTokenKey)
        self.me = result.me
    }

    // MARK: - Logout
    func logout() {
        try? Auth.auth().signOut()
        Keychain.deleteToken(for: accessTokenKey)
        me = nil
    }
}

// MARK: - Apple nonce helpers (inside this file)
private func randomNonceString(length: Int = 32) -> String {
    let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
    var result = ""
    var remaining = length
    while remaining > 0 {
        var random: UInt8 = 0
        _ = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
        if random < charset.count {
            result.append(charset[Int(random)])
            remaining -= 1
        }
    }
    return result
}

private func sha256(_ input: String) -> String {
    let data = Data(input.utf8)
    let hash = SHA256.hash(data: data)
    return hash.map { String(format: "%02x", $0) }.joined()
}
