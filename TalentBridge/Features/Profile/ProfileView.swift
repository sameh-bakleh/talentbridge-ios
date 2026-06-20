import ComposableArchitecture
import SwiftUI

struct ProfileView: View {
  let store: StoreOf<ProfileFeature>

  var body: some View {
    NavigationStack {
      Form {
        Section("Account") {
          LabeledContent("Name", value: store.user.name)
          LabeledContent("Email", value: store.user.email)
          LabeledContent("Role", value: store.user.role.rawValue)
        }
        Section {
          Button("Sign out", role: .destructive) {
            store.send(.logoutTapped)
          }
        }
      }
      .navigationTitle("Profile")
    }
  }
}
