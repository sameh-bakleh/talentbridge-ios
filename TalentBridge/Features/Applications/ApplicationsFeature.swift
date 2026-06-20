import ComposableArchitecture
import Foundation

@Reducer
struct ApplicationsFeature {
  @ObservableState
  struct State: Equatable {
    var applications: [Application] = []
    var isLoading = false
    var errorMessage: String?
  }

  enum Action {
    case onAppear
    case refresh
    case response(Result<[Application], Error>)
  }

  @Dependency(\.graphQLClient) var graphQL
  @Dependency(\.authTokenStore) var tokenStore

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .onAppear, .refresh:
        state.isLoading = true
        return .run { send in
          let token = tokenStore.loadToken() ?? ""
          await send(.response(Result {
            try await graphQL.fetchMyApplications(token)
          }))
        }

      case let .response(.success(items)):
        state.isLoading = false
        state.applications = items
        return .none

      case let .response(.failure(error)):
        state.isLoading = false
        state.errorMessage = error.localizedDescription
        return .none
      }
    }
  }
}

extension ApplicationsFeature.Action: Equatable {
  static func == (lhs: ApplicationsFeature.Action, rhs: ApplicationsFeature.Action) -> Bool {
    switch (lhs, rhs) {
    case (.onAppear, .onAppear), (.refresh, .refresh):
      return true
    default:
      return false
    }
  }
}
