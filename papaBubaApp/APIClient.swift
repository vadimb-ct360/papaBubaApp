//
//  APIClient.swift
//  papaBubaApp
//
//  Created by Vadim Bashurov on 04.09.2025.
//

import Foundation

enum APIError: Error { case invalidResponse, http(Int), noResult }

final class APIClient {
  static let shared = APIClient()
  private init() {}

  private let endpoint = URL(string: "https://api.court360.ai/rpc/client")!
  private let decoder: JSONDecoder = {
    let d = JSONDecoder()
    d.keyDecodingStrategy = .useDefaultKeys
    return d
  }()

  func firebaseLogin(idToken: String) async throws -> FirebaseLoginResult {
    let body = JSONRPCRequest(method: "auth.firebaseLogin",
                              params: FirebaseLoginParams(fbIdToken: idToken),
                              id: 1)
    var req = URLRequest(url: endpoint)
    req.httpMethod = "POST"
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    req.httpBody = try JSONEncoder().encode(body)
// Use debugFlag if server doesnt work in Simulator
    let debugFlag = true
      if debugFlag {
          let json = """
      {
        "jsonrpc":"2.0",
        "result":{"accessToken":"xxx","me":{"id":1,"name":"John Doe"}},
        "id":1
      }
      """
          let rpc = try decoder.decode(JSONRPCResponse<FirebaseLoginResult>.self, from: Data(json.utf8))
          guard let result = rpc.result else { throw APIError.noResult }
          return result
      } else {
          
          let (data, resp) = try await URLSession.shared.data(for: req)
          guard let http = resp as? HTTPURLResponse else { throw APIError.invalidResponse }
          guard (200...299).contains(http.statusCode) else { throw APIError.http(http.statusCode) }
          
          let rpc = try decoder.decode(JSONRPCResponse<FirebaseLoginResult>.self, from: data)
          if let e = rpc.error { throw e }
          guard let result = rpc.result else { throw APIError.noResult }
          return result
      }
  }
}
