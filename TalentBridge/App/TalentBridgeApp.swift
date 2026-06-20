import ComposableArchitecture
import SwiftUI

@main
struct TalentBridgeApp: App {
  @State private var store = Store(initialState: AppFeature.State()) {
    AppFeature()
  }

  init() {
    Observability.bootstrap()
  }

  var body: some Scene {
    WindowGroup {
      AppView(store: store)
    }
  }
}
