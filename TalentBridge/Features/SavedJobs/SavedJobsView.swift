import ComposableArchitecture
import SwiftUI

struct SavedJobsView: View {
  let store: StoreOf<SavedJobsFeature>

  var body: some View {
    NavigationStack {
      Group {
        if store.isLoading && store.jobs.isEmpty {
          ProgressView()
        } else if let error = store.errorMessage, store.jobs.isEmpty {
          ErrorBanner(message: error) { store.send(.refresh) }
        } else if store.jobs.isEmpty {
          EmptyStateView(title: "No saved jobs", message: "Bookmark jobs to revisit them later.")
        } else {
          List(store.jobs) { job in
            JobRowView(job: job)
          }
          .refreshable { store.send(.refresh) }
        }
      }
      .navigationTitle("Saved")
      .onAppear { store.send(.onAppear) }
    }
  }
}
