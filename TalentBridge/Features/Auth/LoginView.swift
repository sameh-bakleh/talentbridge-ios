import ComposableArchitecture
import SwiftUI

struct LoginView: View {
  @Bindable var store: StoreOf<LoginFeature>

  var body: some View {
    NavigationStack {
      VStack(spacing: 24) {
        VStack(spacing: 8) {
          Text("TalentBridge")
            .font(.largeTitle.bold())
          Text("Recruitment marketplace demo")
            .foregroundStyle(.secondary)
        }
        .padding(.top, 40)

        VStack(spacing: 12) {
          TextField("Email", text: $store.email)
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .autocapitalization(.none)
            .textFieldStyle(.roundedBorder)
          SecureField("Password", text: $store.password)
            .textFieldStyle(.roundedBorder)
        }

        if let error = store.errorMessage {
          Text(error).font(.footnote).foregroundStyle(.red)
        }

        PrimaryButton(title: "Sign in", isLoading: store.isLoading) {
          store.send(.loginTapped)
        }

        Text("Demo: candidate@talentbridge.demo / password")
          .font(.caption)
          .foregroundStyle(.secondary)

        Spacer()
      }
      .padding()
      .navigationTitle("Sign in")
    }
  }
}
