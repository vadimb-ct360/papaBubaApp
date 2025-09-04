//
//  Keychain.swift
//  papaBubaApp
//
//  Created by Vadim Bashurov on 04.09.2025.
//

import Foundation
import Security

enum Keychain {
  static func set(token: String, for key: String) throws {
    let data = Data(token.utf8)
    let q: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrAccount as String: key,
      kSecValueData as String: data
    ]
    SecItemDelete(q as CFDictionary)
    let status = SecItemAdd(q as CFDictionary, nil)
    guard status == errSecSuccess else {
      throw NSError(domain: "Keychain", code: Int(status))
    }
  }

  static func getToken(for key: String) -> String? {
    let q: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrAccount as String: key,
      kSecReturnData as String: true,
      kSecMatchLimit as String: kSecMatchLimitOne
    ]
    var item: CFTypeRef?
    guard SecItemCopyMatching(q as CFDictionary, &item) == errSecSuccess,
          let data = item as? Data,
          let str = String(data: data, encoding: .utf8) else { return nil }
    return str
  }

  static func deleteToken(for key: String) {
    let q: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrAccount as String: key
    ]
    SecItemDelete(q as CFDictionary)
  }
}
