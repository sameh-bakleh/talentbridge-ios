import ComposableArchitecture
import Foundation

@Reducer
struct JobDetailFeature {
  @ObservableState
  struct State: Equatable, Identifiable {
    var id: String { job.id }
    var job: Job
    var isSaving = false
    var isApplying = false
    var message: String?
    var errorMessage: String?
  }

  enum Action {
    case saveTapped
    case applyTapped
    case saveResponse(Result<Void, Error>)
    case applyResponse(Result<Application, Error>)
    case dismissMessage
  }

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      @Dependency(\.graphQLClient) var graphQL
      @Dependency(\.authTokenStore) var tokenStore

      switch action {
      case .saveTapped:
        state.isSaving = true
        state.errorMessage = nil
        let jobId = state.job.id
        let saved = state.job.isSavedValue
        return .run { send in
          let token = tokenStore.loadToken() ?? ""
          await send(.saveResponse(Result {
            if saved {
              try await graphQL.unsaveJob(jobId, token)
            } else {
              try await graphQL.saveJob(jobId, token)
            }
          }))
        }

      case .saveResponse(.success):
        state.isSaving = false
        state.job = Job(
          id: state.job.id,
          title: state.job.title,
          description: state.job.description,
          city: state.job.city,
          employmentType: state.job.employmentType,
          level: state.job.level,
          salaryMin: state.job.salaryMin,
          salaryMax: state.job.salaryMax,
          status: state.job.status,
          isSaved: !state.job.isSavedValue,
          company: state.job.company
        )
        state.message = state.job.isSavedValue ? "Job saved" : "Removed from saved"
        return .none

      case let .saveResponse(.failure(error)):
        state.isSaving = false
        state.errorMessage = error.localizedDescription
        return .none

      case .applyTapped:
        state.isApplying = true
        state.errorMessage = nil
        let jobId = state.job.id
        return .run { send in
          let token = tokenStore.loadToken() ?? ""
          await send(.applyResponse(Result {
            try await graphQL.applyToJob(jobId, nil, token)
          }))
        }

      case .applyResponse(.success):
        state.isApplying = false
        state.message = "Application submitted"
        return .none

      case let .applyResponse(.failure(error)):
        state.isApplying = false
        state.errorMessage = error.localizedDescription
        return .none

      case .dismissMessage:
        state.message = nil
        return .none
      }
    }
  }
}

extension JobDetailFeature.Action: Equatable {
  static func == (lhs: JobDetailFeature.Action, rhs: JobDetailFeature.Action) -> Bool {
    switch (lhs, rhs) {
    case (.saveTapped, .saveTapped), (.applyTapped, .applyTapped), (.dismissMessage, .dismissMessage):
      return true
    default:
      return false
    }
  }
}
