import Foundation

struct User: Equatable, Codable, Identifiable, Sendable {
  let id: String
  let name: String
  let email: String
  let role: UserRole
}

enum UserRole: String, Codable, Sendable {
  case admin = "ADMIN"
  case company = "COMPANY"
  case candidate = "CANDIDATE"
}

struct Job: Equatable, Identifiable, Codable, Sendable {
  let id: String
  let title: String
  let description: String
  let city: String
  let employmentType: String
  let level: String
  let salaryMin: Int?
  let salaryMax: Int?
  let status: String
  let isSaved: Bool?
  let company: CompanyRef?

  struct CompanyRef: Equatable, Codable, Sendable {
    let name: String
  }

  var companyName: String? { company?.name }
  var isSavedValue: Bool { isSaved ?? false }
}

struct Application: Equatable, Identifiable, Codable, Sendable {
  let id: String
  let status: String
  let coverLetter: String?
  let job: JobSummary

  struct JobSummary: Equatable, Codable, Sendable {
    let id: String
    let title: String
    let city: String
  }

  enum CodingKeys: String, CodingKey {
    case id, status, job
    case coverLetter
  }
}

struct JobsPage: Equatable, Sendable {
  let items: [Job]
  let hasMore: Bool
  let nextPage: Int?
}

struct JobFilter: Equatable, Sendable {
  var keyword: String = ""
  var city: String = ""
  var employmentType: String = ""
  var level: String = ""
  var page: Int = 1
}
