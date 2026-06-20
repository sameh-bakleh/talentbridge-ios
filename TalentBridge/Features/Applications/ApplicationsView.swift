import ComposableArchitecture
import SwiftUI

struct ApplicationsView: View {
  let store: StoreOf<ApplicationsFeature>

  var body: some View {
    NavigationStack {
      Group {
        if store.isLoading && store.applications.isEmpty {
          ProgressView()
        } else if store.applications.isEmpty {
          EmptyStateView(title: "No applications", message: "Apply to jobs to track status here.")
        } else {
          List(store.applications) { app in
            VStack(alignment: .leading, spacing: 4) {
              Text(app.job.title).font(.headline)
              Text(app.job.city).font(.caption).foregroundStyle(.secondary)
              Text(app.status).font(.subheadline).foregroundStyle(MarketplaceTheme.accent)
            }
          }
          .refreshable { store.send(.refresh) }
        }
      }
      .navigationTitle("Applications")
      .onAppear { store.send(.onAppear) }
    }
  }
}
