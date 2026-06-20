import ComposableArchitecture
import Foundation

@Reducer
struct LoginFeature {
  @ObservableState
  struct State: Equatable {
    var email = "candidate@talentbridge.demo"
    var password = "password"
    var isLoading = false
    var errorMessage: String?
  }

  enum Action: BindableAction {
    case binding(BindingAction<State>)
    case loginTapped
    case loginResponse(Result<(User, String), Error>)
    case delegate(Delegate)

    enum Delegate: Equatable {
      case didLogin(User, String)
    }
  }

  var body: some ReducerOf<Self> {
    BindingReducer()
    Reduce { state, action in
      @Dependency(\.graphQLClient) var graphQL
      @Dependency(\.authTokenStore) var tokenStore

      switch action {
      case .binding:
        return .none

      case .loginTapped:
        state.isLoading = true
        state.errorMessage = nil
        let email = state.email
        let password = state.password
        return .run { send in
          await send(.loginResponse(Result {
            try await graphQL.login(email, password)
          }))
        }

      case let .loginResponse(.success((user, token))):
        state.isLoading = false
        tokenStore.saveToken(token)
        return .send(.delegate(.didLogin(user, token)))

      case let .loginResponse(.failure(error)):
        state.isLoading = false
        state.errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        Observability.capture(error: error, context: ["feature": "login"])
        return .none

      case .delegate:
        return .none
      }
    }
  }
}

extension LoginFeature.Action: Equatable {
  static func == (lhs: LoginFeature.Action, rhs: LoginFeature.Action) -> Bool {
    switch (lhs, rhs) {
    case (.binding, .binding), (.loginTapped, .loginTapped), (.delegate, .delegate):
      return true
    case let (.loginResponse(.success(l)), .loginResponse(.success(r))):
      return l.0 == r.0 && l.1 == r.1
    case let (.loginResponse(.failure(l)), .loginResponse(.failure(r))):
      return l.localizedDescription == r.localizedDescription
    default:
      return false
    }
  }
}
