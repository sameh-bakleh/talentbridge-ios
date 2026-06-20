import ComposableArchitecture
import SwiftUI

struct AppView: View {
  @Bindable var store: StoreOf<AppFeature>

  var body: some View {
    Group {
      if let _ = store.session {
        SessionView(store: store.scope(state: \.session!, action: \.session))
      } else {
        LoginView(store: store.scope(state: \.login, action: \.login))
      }
    }
    .task { store.send(.restoreSession) }
    .tint(MarketplaceTheme.accent)
  }
}

struct SessionView: View {
  @Bindable var store: StoreOf<SessionFeature>

  var body: some View {
    TabView(selection: $store.selectedTab.sending(\.tabSelected)) {
      JobsListView(store: store.scope(state: \.jobs, action: \.jobs))
        .tabItem { Label("Jobs", systemImage: "briefcase") }
        .tag(SessionFeature.State.Tab.jobs)

      SavedJobsView(store: store.scope(state: \.savedJobs, action: \.savedJobs))
        .tabItem { Label("Saved", systemImage: "bookmark") }
        .tag(SessionFeature.State.Tab.saved)

      ApplicationsView(store: store.scope(state: \.applications, action: \.applications))
        .tabItem { Label("Applications", systemImage: "doc.text") }
        .tag(SessionFeature.State.Tab.applications)

      ProfileView(store: store.scope(state: \.profile, action: \.profile))
        .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        .tag(SessionFeature.State.Tab.profile)
    }
  }
}
