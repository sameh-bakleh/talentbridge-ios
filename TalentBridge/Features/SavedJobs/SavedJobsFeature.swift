import ComposableArchitecture
import Foundation

@Reducer
struct SavedJobsFeature {
  @ObservableState
  struct State: Equatable {
    var jobs: [Job] = []
    var isLoading = false
    var errorMessage: String?
  }

  enum Action {
    case onAppear
    case refresh
    case response(Result<[Job], Error>)
  }

  @Dependency(\.graphQLClient) var graphQL
  @Dependency(\.authTokenStore) var tokenStore

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .onAppear, .refresh:
        state.isLoading = true
        state.errorMessage = nil
        return .run { send in
          let token = tokenStore.loadToken() ?? ""
          await send(.response(Result {
            try await graphQL.fetchSavedJobs(token)
          }))
        }

      case let .response(.success(jobs)):
        state.isLoading = false
        state.jobs = jobs
        return .none

      case let .response(.failure(error)):
        state.isLoading = false
        state.errorMessage = error.localizedDescription
        return .none
      }
    }
  }
}

extension SavedJobsFeature.Action: Equatable {
  static func == (lhs: SavedJobsFeature.Action, rhs: SavedJobsFeature.Action) -> Bool {
    switch (lhs, rhs) {
    case (.onAppear, .onAppear), (.refresh, .refresh):
      return true
    default:
      return false
    }
  }
}
