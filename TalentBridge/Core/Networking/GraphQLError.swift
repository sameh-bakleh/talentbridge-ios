import Foundation

enum GraphQLError: Error, Equatable, LocalizedError {
  case unauthorized
  case server(message: String)
  case decoding
  case transport(String)
  case noData

  var errorDescription: String? {
    switch self {
    case .unauthorized: "Session expired. Please sign in again."
    case let .server(message): message
    case .decoding: "Unexpected response from server."
    case let .transport(message): message
    case .noData: "No data returned."
    }
  }
}

struct GraphQLRequest: Encodable, Sendable {
  let query: String
  let variables: [String: AnyEncodable]?

  init(query: String, variables: [String: AnyEncodable]? = nil) {
    self.query = query
    self.variables = variables
  }
}

struct AnyEncodable: Encodable, @unchecked Sendable {
  private let encode: (Encoder) throws -> Void

  init<T: Encodable>(_ value: T) {
    encode = value.encode
  }

  func encode(to encoder: Encoder) throws {
    try encode(encoder)
  }
}

struct GraphQLResponse<T: Decodable>: Decodable {
  let data: T?
  let errors: [GraphQLResponseError]?
}

struct GraphQLResponseError: Decodable, Equatable {
  let message: String
}
