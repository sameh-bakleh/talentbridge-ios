import ComposableArchitecture
import Foundation

struct GraphQLClient: Sendable {
  var login: @Sendable (String, String) async throws -> (User, String)
  var logout: @Sendable (String) async throws -> Void
  var fetchMe: @Sendable (String) async throws -> User
  var fetchJobs: @Sendable (String?, JobFilter) async throws -> JobsPage
  var fetchJob: @Sendable (String, String?) async throws -> Job
  var fetchSavedJobs: @Sendable (String) async throws -> [Job]
  var fetchMyApplications: @Sendable (String) async throws -> [Application]
  var saveJob: @Sendable (String, String) async throws -> Void
  var unsaveJob: @Sendable (String, String) async throws -> Void
  var applyToJob: @Sendable (String, String?, String) async throws -> Application

  static let live = GraphQLClient(client: GraphQLHTTPClient())

  init(client: any GraphQLClientProtocol) {
    login = { try await client.login(email: $0, password: $1) }
    logout = { try await client.logout(token: $0) }
    fetchMe = { try await client.fetchMe(token: $0) }
    fetchJobs = { try await client.fetchJobs(token: $0, filter: $1) }
    fetchJob = { try await client.fetchJob(id: $0, token: $1) }
    fetchSavedJobs = { try await client.fetchSavedJobs(token: $0) }
    fetchMyApplications = { try await client.fetchMyApplications(token: $0) }
    saveJob = { try await client.saveJob(jobId: $0, token: $1) }
    unsaveJob = { try await client.unsaveJob(jobId: $0, token: $1) }
    applyToJob = { try await client.applyToJob(jobId: $0, coverLetter: $1, token: $2) }
  }

  init(
    login: @escaping @Sendable (String, String) async throws -> (User, String) = { _, _ in
      throw GraphQLError.noData
    },
    logout: @escaping @Sendable (String) async throws -> Void = { _ in },
    fetchMe: @escaping @Sendable (String) async throws -> User = { _ in throw GraphQLError.noData },
    fetchJobs: @escaping @Sendable (String?, JobFilter) async throws -> JobsPage = { _, _ in
      JobsPage(items: [], hasMore: false, nextPage: nil)
    },
    fetchJob: @escaping @Sendable (String, String?) async throws -> Job = { _, _ in throw GraphQLError.noData },
    fetchSavedJobs: @escaping @Sendable (String) async throws -> [Job] = { _ in [] },
    fetchMyApplications: @escaping @Sendable (String) async throws -> [Application] = { _ in [] },
    saveJob: @escaping @Sendable (String, String) async throws -> Void = { _, _ in },
    unsaveJob: @escaping @Sendable (String, String) async throws -> Void = { _, _ in },
    applyToJob: @escaping @Sendable (String, String?, String) async throws -> Application = { _, _, _ in
      throw GraphQLError.noData
    }
  ) {
    self.login = login
    self.logout = logout
    self.fetchMe = fetchMe
    self.fetchJobs = fetchJobs
    self.fetchJob = fetchJob
    self.fetchSavedJobs = fetchSavedJobs
    self.fetchMyApplications = fetchMyApplications
    self.saveJob = saveJob
    self.unsaveJob = unsaveJob
    self.applyToJob = applyToJob
  }
}

extension GraphQLClient: DependencyKey {
  static let liveValue = GraphQLClient.live
  static let testValue = GraphQLClient.live
}

extension DependencyValues {
  var graphQLClient: GraphQLClient {
    get { self[GraphQLClient.self] }
    set { self[GraphQLClient.self] = newValue }
  }
}
