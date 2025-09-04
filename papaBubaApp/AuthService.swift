//
//  AuthService.swift
//  papaBubaApp
//
//  Created by Vadim Bashurov on 04.09.2025.
//

import Foundation
import FirebaseAuth
import GoogleSignIn

enum AuthProviderPayload {
  case google(idToken: String, accessToken: String)
  case apple(idToken: String, nonce: String)
}

final class AuthService {
  static let shared = AuthService()
  private init() {}

  func signIn(with payload: AuthProviderPayload) async throws -> User {
    switch payload {
    case let .google(idToken, accessToken):
      let cred = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
      let result = try await Auth.auth().signIn(with: cred)
      return result.user

    case let .apple(idToken, nonce):
      let cred = OAuthProvider.credential(withProviderID: "apple.com",
                                          idToken: idToken,
                                          rawNonce: nonce)
      let result = try await Auth.auth().signIn(with: cred)
      return result.user
    }
  }

  func signOut() throws {
    try Auth.auth().signOut()
  }

  var currentUser: User? { Auth.auth().currentUser }
}
