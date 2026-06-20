import ComposableArchitecture
import Foundation

@Reducer
struct JobsListFeature {
  @ObservableState
  struct State: Equatable {
    var jobs: [Job] = []
    var filter = JobFilter()
    var isLoading = false
    var isLoadingMore = false
    var errorMessage: String?
    @Presents var detail: JobDetailFeature.State?
  }

  enum Action {
    case onAppear
    case refresh
    case loadMore
    case filterChanged
    case filterApplied(keyword: String, city: String)
    case jobsResponse(Result<JobsPage, Error>, append: Bool)
    case jobTapped(Job)
    case detail(PresentationAction<JobDetailFeature.Action>)
  }

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      @Dependency(\.graphQLClient) var graphQL
      @Dependency(\.authTokenStore) var tokenStore

      switch action {
      case .onAppear, .refresh:
        state.isLoading = true
        state.errorMessage = nil
        state.filter.page = 1
        let filter = state.filter
        return .run { send in
          let token = tokenStore.loadToken()
          await send(.jobsResponse(Result {
            try await graphQL.fetchJobs(token, filter)
          }, append: false))
        }

      case .filterChanged:
        state.filter.page = 1
        state.isLoading = true
        let filter = state.filter
        return .run { send in
          let token = tokenStore.loadToken()
          await send(.jobsResponse(Result {
            try await graphQL.fetchJobs(token, filter)
          }, append: false))
        }

      case let .filterApplied(keyword, city):
        state.filter.keyword = keyword
        state.filter.city = city
        state.filter.page = 1
        state.isLoading = true
        let filter = state.filter
        return .run { send in
          let token = tokenStore.loadToken()
          await send(.jobsResponse(Result {
            try await graphQL.fetchJobs(token, filter)
          }, append: false))
        }

      case .loadMore:
        guard !state.isLoadingMore, !state.jobs.isEmpty else { return .none }
        state.isLoadingMore = true
        let filter = JobFilter(
          keyword: state.filter.keyword,
          city: state.filter.city,
          employmentType: state.filter.employmentType,
          level: state.filter.level,
          page: state.filter.page + 1
        )
        return .run { send in
          let token = tokenStore.loadToken()
          await send(.jobsResponse(Result {
            try await graphQL.fetchJobs(token, filter)
          }, append: true))
        }

      case let .jobsResponse(.success(page), append):
        state.isLoading = false
        state.isLoadingMore = false
        if append {
          state.jobs.append(contentsOf: page.items)
        } else {
          state.jobs = page.items
        }
        if page.hasMore {
          state.filter.page = page.nextPage ?? state.filter.page
        }
        return .none

      case let .jobsResponse(.failure(error), _):
        state.isLoading = false
        state.isLoadingMore = false
        state.errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        return .none

      case let .jobTapped(job):
        state.detail = JobDetailFeature.State(job: job)
        return .none

      case .detail:
        return .none
      }
    }
    .ifLet(\.$detail, action: \.detail) {
      JobDetailFeature()
    }
  }
}

extension JobsListFeature.Action: Equatable {
  static func == (lhs: JobsListFeature.Action, rhs: JobsListFeature.Action) -> Bool {
    switch (lhs, rhs) {
    case (.onAppear, .onAppear), (.refresh, .refresh), (.loadMore, .loadMore), (.filterChanged, .filterChanged):
      return true
    case let (.jobTapped(l), .jobTapped(r)):
      return l == r
    default:
      return false
    }
  }
}
