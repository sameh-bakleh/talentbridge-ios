import ComposableArchitecture
import Foundation

@Reducer
struct AppFeature {
  @ObservableState
  struct State: Equatable {
    var login = LoginFeature.State()
    var session: SessionFeature.State?
  }

  enum Action {
    case login(LoginFeature.Action)
    case session(SessionFeature.Action)
    case restoreSession
  }

  @Dependency(\.authTokenStore) var tokenStore
  @Dependency(\.graphQLClient) var graphQL

  var body: some ReducerOf<Self> {
    Scope(state: \.login, action: \.login) {
      LoginFeature()
    }
    Reduce { state, action in
      switch action {
      case .restoreSession:
        guard let token = tokenStore.loadToken(), !token.isEmpty else { return .none }
        return .run { send in
          do {
            let user = try await graphQL.fetchMe(token)
            await send(.session(.authenticated(user)))
          } catch {
            tokenStore.clearToken()
          }
        }

      case let .login(.delegate(.didLogin(user, _))):
        state.login = LoginFeature.State()
        state.session = SessionFeature.State(user: user)
        return .none

      case .session(.delegate(.didLogout)):
        state.session = nil
        return .none

      case .login, .session:
        return .none
      }
    }
    .ifLet(\.session, action: \.session) {
      SessionFeature()
    }
  }
}

extension AppFeature.Action: Equatable {}
