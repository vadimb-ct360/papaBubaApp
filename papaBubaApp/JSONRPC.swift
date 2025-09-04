//
//  JSONRPC.swift
//  papaBubaApp
//
//  Created by Vadim Bashurov on 04.09.2025.
//

import Foundation

struct JSONRPCRequest<P: Encodable>: Encodable {
  let jsonrpc = "2.0"
  let method: String
  let params: P
  let id: Int
}

struct JSONRPCResponse<R: Decodable>: Decodable {
  let jsonrpc: String
  let result: R?
  let error: JSONRPCErrorPayload?
  let id: Int
}

struct JSONRPCErrorPayload: Decodable, Error {
  let code: Int
  let message: String
  let data: String?
}

// ---- Specific payloads for auth.firebaseLogin ----

struct FirebaseLoginParams: Encodable {
  let fbIdToken: String
}

struct FirebaseLoginResult: Decodable {
  let accessToken: String
  let me: Me
}

struct Me: Decodable {
  let id: Int
  let name: String
}
