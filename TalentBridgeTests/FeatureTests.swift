import XCTest
@testable import TalentBridge

final class GraphQLClientTests: XCTestCase {
  func testFetchJobsMock() async throws {
    let job = Job(
      id: "1",
      title: "Engineer",
      description: "Build",
      city: "Berlin",
      employmentType: "FULL_TIME",
      level: "SENIOR",
      salaryMin: nil,
      salaryMax: nil,
      status: "PUBLISHED",
      isSaved: false,
      company: .init(name: "Acme")
    )

    let client = GraphQLClient(
      fetchJobs: { _, _ in JobsPage(items: [job], hasMore: false, nextPage: nil) }
    )

    let page = try await client.fetchJobs(nil, JobFilter())
    XCTAssertEqual(page.items, [job])
  }

  func testFetchJobsFailure() async {
    struct TestError: Error {}
    let client = GraphQLClient(fetchJobs: { _, _ in throw TestError() })

    do {
      _ = try await client.fetchJobs(nil, JobFilter())
      XCTFail("Expected error")
    } catch {
      XCTAssertTrue(error is TestError)
    }
  }

  func testLoginMock() async throws {
    let user = User(id: "1", name: "Sam", email: "a@b.com", role: .candidate)
    let client = GraphQLClient(login: { _, _ in (user, "token") })
    let result = try await client.login("a@b.com", "password")
    XCTAssertEqual(result.0, user)
    XCTAssertEqual(result.1, "token")
  }

  func testApplyMock() async throws {
    let application = Application(
      id: "a1",
      status: "Submitted",
      coverLetter: nil,
      job: .init(id: "1", title: "Role", city: "Berlin")
    )
    let client = GraphQLClient(applyToJob: { _, _, _ in application })
    let result = try await client.applyToJob("1", "Hello", "token")
    XCTAssertEqual(result.id, "a1")
  }
}

final class AuthTokenStoreTests: XCTestCase {
  func testInMemoryTokenRoundTrip() {
    let store = InMemoryTokenStore()
    XCTAssertNil(store.loadToken())
    store.saveToken("abc")
    XCTAssertEqual(store.loadToken(), "abc")
    store.clearToken()
    XCTAssertNil(store.loadToken())
  }
}

final class DomainModelTests: XCTestCase {
  func testJobIsSavedValueDefaultsFalse() {
    let job = Job(
      id: "1", title: "T", description: "D", city: "C",
      employmentType: "FULL_TIME", level: "MID", salaryMin: nil, salaryMax: nil,
      status: "PUBLISHED", isSaved: nil, company: nil
    )
    XCTAssertFalse(job.isSavedValue)
  }

  func testJobFilterDefaults() {
    let filter = JobFilter()
    XCTAssertEqual(filter.page, 1)
    XCTAssertTrue(filter.keyword.isEmpty)
  }
}
