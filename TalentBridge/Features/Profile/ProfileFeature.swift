import ComposableArchitecture
import Foundation

@Reducer
struct ProfileFeature {
  @ObservableState
  struct State: Equatable {
    var user: User
  }

  enum Action {
    case logoutTapped
    case delegate(Delegate)

    enum Delegate: Equatable {
      case didLogout
    }
  }

  @Dependency(\.graphQLClient) var graphQL
  @Dependency(\.authTokenStore) var tokenStore

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .logoutTapped:
        return .run { send in
          if let token = tokenStore.loadToken() {
            try? await graphQL.logout(token)
          }
          tokenStore.clearToken()
          await send(.delegate(.didLogout))
        }
      case .delegate:
        return .none
      }
    }
  }
}

extension ProfileFeature.Action: Equatable {}
