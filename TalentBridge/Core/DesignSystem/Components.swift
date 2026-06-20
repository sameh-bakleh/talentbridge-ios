import SwiftUI

enum MarketplaceTheme {
  static let accent = Color(red: 0.11, green: 0.45, blue: 0.78)
  static let background = Color(.systemGroupedBackground)
  static let card = Color(.secondarySystemGroupedBackground)
}

struct PrimaryButton: View {
  let title: String
  var isLoading: Bool = false
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack {
        if isLoading {
          ProgressView().tint(.white)
        }
        Text(title).fontWeight(.semibold)
      }
      .frame(maxWidth: .infinity)
      .padding()
      .background(MarketplaceTheme.accent)
      .foregroundStyle(.white)
      .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    .disabled(isLoading)
  }
}

struct EmptyStateView: View {
  let title: String
  let message: String
  var actionTitle: String?
  var action: (() -> Void)?

  var body: some View {
    VStack(spacing: 12) {
      Image(systemName: "tray")
        .font(.largeTitle)
        .foregroundStyle(.secondary)
      Text(title).font(.headline)
      Text(message).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
      if let actionTitle, let action {
        Button(actionTitle, action: action)
          .buttonStyle(.borderedProminent)
      }
    }
    .padding()
  }
}

struct ErrorBanner: View {
  let message: String
  let retry: () -> Void

  var body: some View {
    VStack(spacing: 8) {
      Text(message).font(.subheadline).foregroundStyle(.red)
      Button("Retry", action: retry).buttonStyle(.bordered)
    }
    .padding()
  }
}
