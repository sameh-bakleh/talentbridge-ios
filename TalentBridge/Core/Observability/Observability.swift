import Foundation
import Sentry

enum Observability {
  enum Level {
    case warning, error
  }

  static func bootstrap() {
    #if DEBUG
    guard ProcessInfo.processInfo.environment["SENTRY_DSN"] != nil else { return }
    #endif
    SentrySDK.start { options in
      options.dsn = ProcessInfo.processInfo.environment["SENTRY_DSN"] ?? ""
      options.enabled = !(options.dsn?.isEmpty ?? true)
      options.environment = "development"
      options.tracesSampleRate = 0.2
    }
  }

  static func capture(error: Error, context: [String: String] = [:]) {
    let event = Event(level: .error)
    event.message = SentryMessage(formatted: error.localizedDescription)
    event.extra = context
    SentrySDK.capture(event: event)
  }

  static func captureMessage(_ message: String, level: Level) {
    let sentryLevel: SentryLevel = level == .warning ? .warning : .error
    SentrySDK.capture(message: message) { scope in
      scope.setLevel(sentryLevel)
    }
  }
}
