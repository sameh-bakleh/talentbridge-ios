import ComposableArchitecture
import Foundation
import Security

protocol AuthTokenStoreProtocol: Sendable {
  func saveToken(_ token: String)
  func loadToken() -> String?
  func clearToken()
}

struct KeychainTokenStore: AuthTokenStoreProtocol {
  private let service = "com.sameh.talentbridge"
  private let account = "auth-token"

  func saveToken(_ token: String) {
    let data = Data(token.utf8)
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
    SecItemDelete(query as CFDictionary)
    var add = query
    add[kSecValueData as String] = data
    SecItemAdd(add as CFDictionary, nil)
  }

  func loadToken() -> String? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecReturnData as String: true,
      kSecMatchLimit as String: kSecMatchLimitOne,
    ]
    var item: CFTypeRef?
    guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
          let data = item as? Data,
          let token = String(data: data, encoding: .utf8) else {
      return nil
    }
    return token
  }

  func clearToken() {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
    SecItemDelete(query as CFDictionary)
  }
}

private enum AuthTokenStoreKey: DependencyKey {
  static let liveValue: any AuthTokenStoreProtocol = KeychainTokenStore()
  static let testValue: any AuthTokenStoreProtocol = InMemoryTokenStore()
}

extension DependencyValues {
  var authTokenStore: any AuthTokenStoreProtocol {
    get { self[AuthTokenStoreKey.self] }
    set { self[AuthTokenStoreKey.self] = newValue }
  }
}

struct InMemoryTokenStore: AuthTokenStoreProtocol {
  final class Box: @unchecked Sendable {
    var token: String?
  }
  let box = Box()

  func saveToken(_ token: String) { box.token = token }
  func loadToken() -> String? { box.token }
  func clearToken() { box.token = nil }
}
