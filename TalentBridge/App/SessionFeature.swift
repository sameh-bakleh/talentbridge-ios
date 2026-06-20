import ComposableArchitecture
import Foundation

@Reducer
struct SessionFeature {
  @ObservableState
  struct State: Equatable {
    var user: User
    var selectedTab: Tab = .jobs
    var jobs = JobsListFeature.State()
    var savedJobs = SavedJobsFeature.State()
    var applications = ApplicationsFeature.State()
    var profile: ProfileFeature.State

    enum Tab: Hashable {
      case jobs, saved, applications, profile
    }

    init(user: User) {
      self.user = user
      self.profile = ProfileFeature.State(user: user)
    }
  }

  enum Action {
    case tabSelected(State.Tab)
    case authenticated(User)
    case jobs(JobsListFeature.Action)
    case savedJobs(SavedJobsFeature.Action)
    case applications(ApplicationsFeature.Action)
    case profile(ProfileFeature.Action)
    case delegate(Delegate)

    enum Delegate: Equatable {
      case didLogout
    }
  }

  var body: some ReducerOf<Self> {
    Scope(state: \.jobs, action: \.jobs) { JobsListFeature() }
    Scope(state: \.savedJobs, action: \.savedJobs) { SavedJobsFeature() }
    Scope(state: \.applications, action: \.applications) { ApplicationsFeature() }
    Scope(state: \.profile, action: \.profile) { ProfileFeature() }
    Reduce { state, action in
      switch action {
      case let .tabSelected(tab):
        state.selectedTab = tab
        return .none
      case let .authenticated(user):
        state.user = user
        state.profile = ProfileFeature.State(user: user)
        return .none
      case .profile(.delegate(.didLogout)):
        return .send(.delegate(.didLogout))
      case .jobs, .savedJobs, .applications, .profile, .delegate:
        return .none
      }
    }
  }
}

extension SessionFeature.Action: Equatable {}
