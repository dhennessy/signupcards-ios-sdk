import SwiftUI

struct UnsubscribeButton: View {
    let subscription: Subscription
    let onUnsubscribe: () -> Void

    @State private var isBusy = false
    @State private var error: String?

    var body: some View {
        VStack(alignment: .leading) {
            CardLink(label: "Unsubscribe", action: unsubscribe)
                .disabled(isBusy)
            if let error {
                Text(error)
                    .font(.callout)
                    .foregroundStyle(.red)
            }
        }
    }

    private func unsubscribe() {
        isBusy = true
        error = nil
        Task {
            defer { isBusy = false }
            do {
                try await subscription.unsubscribe()
                onUnsubscribe()
            } catch {
                self.error = error.localizedDescription
                AccessibilityNotification.Announcement(error.localizedDescription).post()
            }
        }
    }
}
