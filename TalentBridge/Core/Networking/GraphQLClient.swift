import Foundation

protocol GraphQLClientProtocol: Sendable {
  func login(email: String, password: String) async throws -> (User, String)
  func logout(token: String) async throws
  func fetchMe(token: String) async throws -> User
  func fetchJobs(token: String?, filter: JobFilter) async throws -> JobsPage
  func fetchJob(id: String, token: String?) async throws -> Job
  func fetchSavedJobs(token: String) async throws -> [Job]
  func fetchMyApplications(token: String) async throws -> [Application]
  func saveJob(jobId: String, token: String) async throws
  func unsaveJob(jobId: String, token: String) async throws
  func applyToJob(jobId: String, coverLetter: String?, token: String) async throws -> Application
}

struct GraphQLHTTPClient: GraphQLClientProtocol {
  private let session: URLSession
  private let baseURL: URL
  private let decoder: JSONDecoder

  init(session: URLSession = .shared, baseURL: URL? = nil) {
    self.session = session
    self.baseURL = baseURL ?? AppConfiguration.graphQLURL
    self.decoder = JSONDecoder()
    self.decoder.keyDecodingStrategy = .convertFromSnakeCase
  }

  func login(email: String, password: String) async throws -> (User, String) {
    let mutation = """
    mutation Login($email: String!, $password: String!) {
      login(email: $email, password: $password) {
        token
        user { id name email role }
      }
    }
    """
    struct Payload: Decodable {
      struct LoginData: Decodable {
        let token: String
        let user: User
      }
      let login: LoginData
    }
    let data: Payload = try await execute(
      query: mutation,
      variables: ["email": AnyEncodable(email), "password": AnyEncodable(password)],
      token: nil
    )
    return (data.login.user, data.login.token)
  }

  func logout(token: String) async throws {
    let mutation = "mutation { logout }"
    let _: EmptyData = try await execute(query: mutation, variables: nil, token: token)
  }

  func fetchMe(token: String) async throws -> User {
    let query = "query { me { id name email role } }"
    struct Payload: Decodable { let me: User }
    let data: Payload = try await execute(query: query, variables: nil, token: token)
    return data.me
  }

  func fetchJobs(token: String?, filter: JobFilter) async throws -> JobsPage {
    let query = """
    query Jobs($keyword: String, $city: String, $type: EmploymentType, $level: JobLevel, $page: Int) {
      jobs(keyword: $keyword, city: $city, type: $type, level: $level, page: $page) {
        data {
          id title description city employmentType level salaryMin salaryMax status isSaved
          company { name }
        }
        paginatorInfo { hasMorePages currentPage }
      }
    }
    """
    struct Payload: Decodable {
      struct JobsConnection: Decodable {
        struct Paginator: Decodable {
          let hasMorePages: Bool
          let currentPage: Int
        }
        let data: [Job]
        let paginatorInfo: Paginator
      }
      let jobs: JobsConnection
    }
    var vars: [String: AnyEncodable] = ["page": AnyEncodable(filter.page)]
    if !filter.keyword.isEmpty { vars["keyword"] = AnyEncodable(filter.keyword) }
    if !filter.city.isEmpty { vars["city"] = AnyEncodable(filter.city) }
    if !filter.employmentType.isEmpty { vars["type"] = AnyEncodable(filter.employmentType) }
    if !filter.level.isEmpty { vars["level"] = AnyEncodable(filter.level) }

    let data: Payload = try await execute(query: query, variables: vars, token: token)
    let info = data.jobs.paginatorInfo
    return JobsPage(
      items: data.jobs.data,
      hasMore: info.hasMorePages,
      nextPage: info.hasMorePages ? info.currentPage + 1 : nil
    )
  }

  func fetchJob(id: String, token: String?) async throws -> Job {
    let query = """
    query Job($id: ID!) {
      job(id: $id) {
        id title description city employmentType level salaryMin salaryMax status isSaved
        company { name }
      }
    }
    """
    struct Payload: Decodable { let job: Job }
    let payload: Payload = try await execute(
      query: query,
      variables: ["id": AnyEncodable(id)],
      token: token
    )
    return payload.job
  }

  func fetchSavedJobs(token: String) async throws -> [Job] {
    let query = """
    query {
      savedJobs {
        job {
          id title description city employmentType level salaryMin salaryMax status isSaved
          company { name }
        }
      }
    }
    """
    struct Payload: Decodable {
      struct Row: Decodable { let job: Job }
      let savedJobs: [Row]
    }
    let payload: Payload = try await execute(query: query, variables: nil, token: token)
    return payload.savedJobs.map(\.job)
  }

  func fetchMyApplications(token: String) async throws -> [Application] {
    let query = """
    query {
      myApplications {
        id status coverLetter
        job { id title city }
      }
    }
    """
    struct Payload: Decodable { let myApplications: [Application] }
    let payload: Payload = try await execute(query: query, variables: nil, token: token)
    return payload.myApplications
  }

  func saveJob(jobId: String, token: String) async throws {
    let mutation = "mutation($id: ID!) { saveJob(jobId: $id) { id } }"
    let _: EmptySavedJob = try await execute(
      query: mutation,
      variables: ["id": AnyEncodable(jobId)],
      token: token
    )
  }

  func unsaveJob(jobId: String, token: String) async throws {
    let mutation = "mutation($id: ID!) { unsaveJob(jobId: $id) }"
    let _: EmptyData = try await execute(
      query: mutation,
      variables: ["id": AnyEncodable(jobId)],
      token: token
    )
  }

  func applyToJob(jobId: String, coverLetter: String?, token: String) async throws -> Application {
    let mutation = """
    mutation($id: ID!, $cover: String) {
      applyToJob(jobId: $id, coverLetter: $cover) {
        id status coverLetter
        job { id title city }
      }
    }
    """
    struct Payload: Decodable { let applyToJob: Application }
    var vars: [String: AnyEncodable] = ["id": AnyEncodable(jobId)]
    if let coverLetter { vars["cover"] = AnyEncodable(coverLetter) }
    let payload: Payload = try await execute(query: mutation, variables: vars, token: token)
    return payload.applyToJob
  }

  private struct EmptyData: Decodable {}
  private struct EmptySavedJob: Decodable { let saveJob: SavedJobID }
  private struct SavedJobID: Decodable { let id: String }

  private func execute<T: Decodable>(
    query: String,
    variables: [String: AnyEncodable]?,
    token: String?
  ) async throws -> T {
    var request = URLRequest(url: baseURL)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    if let token {
      request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    }
    request.httpBody = try JSONEncoder().encode(GraphQLRequest(query: query, variables: variables))

    let (data, response): (Data, URLResponse)
    do {
      (data, response) = try await session.data(for: request)
    } catch {
      Observability.capture(error: error, context: ["operation": "graphql.transport"])
      throw GraphQLError.transport(error.localizedDescription)
    }

    guard let http = response as? HTTPURLResponse else {
      throw GraphQLError.transport("Invalid response")
    }
    if http.statusCode == 401 {
      throw GraphQLError.unauthorized
    }
    guard (200 ... 299).contains(http.statusCode) else {
      throw GraphQLError.server(message: "HTTP \(http.statusCode)")
    }

    let decoded: GraphQLResponse<T>
    do {
      decoded = try decoder.decode(GraphQLResponse<T>.self, from: data)
    } catch {
      Observability.capture(error: error, context: ["operation": "graphql.decode"])
      throw GraphQLError.decoding
    }
    if let errors = decoded.errors, let first = errors.first {
      Observability.captureMessage(first.message, level: .warning)
      throw GraphQLError.server(message: first.message)
    }
    guard let payload = decoded.data else {
      throw GraphQLError.noData
    }
    return payload
  }
}

private enum AppConfiguration {
  static var graphQLURL: URL {
    if let env = ProcessInfo.processInfo.environment["GRAPHQL_BASE_URL"],
       let url = URL(string: env) {
      return url
    }
    return URL(string: "http://127.0.0.1:8000/graphql")!
  }
}
