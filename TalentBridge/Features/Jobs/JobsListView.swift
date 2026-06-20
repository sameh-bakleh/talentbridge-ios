import ComposableArchitecture
import SwiftUI

struct JobsListView: View {
  @Bindable var store: StoreOf<JobsListFeature>
  @State private var keyword = ""
  @State private var city = ""

  var body: some View {
    NavigationStack {
      Group {
        if store.isLoading && store.jobs.isEmpty {
          ProgressView("Loading jobs…")
        } else if let error = store.errorMessage, store.jobs.isEmpty {
          ErrorBanner(message: error) { store.send(.refresh) }
        } else if store.jobs.isEmpty {
          EmptyStateView(
            title: "No jobs found",
            message: "Try adjusting your filters or pull to refresh.",
            actionTitle: "Refresh",
            action: { store.send(.refresh) }
          )
        } else {
          List {
            Section {
              filterFields
            }
            Section {
              ForEach(store.jobs) { job in
                Button {
                  store.send(.jobTapped(job))
                } label: {
                  JobRowView(job: job)
                }
              }
              if store.isLoadingMore {
                HStack { Spacer(); ProgressView(); Spacer() }
              }
            }
          }
          .refreshable { store.send(.refresh) }
        }
      }
      .navigationTitle("Jobs")
      .onAppear {
        keyword = store.filter.keyword
        city = store.filter.city
        store.send(.onAppear)
      }
      .sheet(item: $store.scope(state: \.detail, action: \.detail)) { detailStore in
        JobDetailView(store: detailStore)
      }
    }
  }

  private var filterFields: some View {
    VStack(spacing: 8) {
      TextField("Keyword", text: $keyword)
        .textFieldStyle(.roundedBorder)
        .onSubmit { applyFilter() }
      HStack {
        TextField("City", text: $city)
          .textFieldStyle(.roundedBorder)
        Button("Search", action: applyFilter)
      }
    }
  }

  private func applyFilter() {
    store.send(.filterApplied(keyword: keyword, city: city))
  }
}

struct JobRowView: View {
  let job: Job

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(job.title).font(.headline)
      Text(job.companyName ?? "Company").font(.subheadline).foregroundStyle(.secondary)
      HStack {
        Label(job.city, systemImage: "mappin.and.ellipse")
        Spacer()
        if job.isSavedValue {
          Image(systemName: "bookmark.fill").foregroundStyle(MarketplaceTheme.accent)
        }
      }
      .font(.caption)
    }
    .padding(.vertical, 4)
  }
}
