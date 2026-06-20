import ComposableArchitecture
import SwiftUI

struct JobDetailView: View {
  @Bindable var store: StoreOf<JobDetailFeature>
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 16) {
          Text(store.job.title).font(.title2.bold())
          Text(store.job.companyName ?? "Company").foregroundStyle(.secondary)
          HStack {
            Label(store.job.city, systemImage: "mappin.and.ellipse")
            Label(store.job.employmentType, systemImage: "clock")
            Label(store.job.level, systemImage: "chart.bar")
          }
          .font(.caption)
          if let min = store.job.salaryMin, let max = store.job.salaryMax {
            Text("€\(min) – €\(max)").font(.subheadline)
          }
          Divider()
          Text(store.job.description).font(.body)

          if let error = store.errorMessage {
            Text(error).foregroundStyle(.red).font(.footnote)
          }

          HStack {
            PrimaryButton(
              title: store.job.isSavedValue ? "Unsave" : "Save",
              isLoading: store.isSaving
            ) {
              store.send(.saveTapped)
            }
            PrimaryButton(title: "Apply", isLoading: store.isApplying) {
              store.send(.applyTapped)
            }
          }
        }
        .padding()
      }
      .navigationTitle("Job details")
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          Button("Close") { dismiss() }
        }
      }
      .alert("Success", isPresented: .init(
        get: { store.message != nil },
        set: { if !$0 { store.send(.dismissMessage) } }
      )) {
        Button("OK") { store.send(.dismissMessage) }
      } message: {
        Text(store.message ?? "")
      }
    }
  }
}
