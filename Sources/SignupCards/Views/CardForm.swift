import SwiftUI

/// The sign-up form.
struct CardForm: View {
    let subscription: Subscription
    let settings: CardSettings
    let accent: Color
    let corners: SignupCardCorners
    let onSignUp: () -> Void

    @State private var email = ""
    @State private var name = ""
    @State private var isBusy = false
    @State private var error: String?
    @FocusState private var focus: Field?

    private enum Field { case email, name }

    var body: some View {
        VStack(alignment: .leading) {
            #if os(macOS)
            ViewThatFits(in: .horizontal) {
                HStack { fields }
                VStack(alignment: .trailing) { fields }
            }
            #else
            fields
            #endif
            if let error {
                Text(error)
                    .font(.callout)
                    .foregroundStyle(.red)
            }
            if let privacyUrl = settings.privacyUrl {
                Link("Privacy policy", destination: privacyUrl)
                    .font(.callout)
                    .tint(.secondary)
            }
        }
    }

    @ViewBuilder private var fields: some View {
        TextField("Email", text: $email, prompt: Text("Email"))
            .textContentType(.emailAddress)
            .autocorrectionDisabled()
            #if os(iOS)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .submitLabel(settings.collectName ? .next : .join)
            #endif
            .focused($focus, equals: .email)
            .onSubmit(submitEmail)
            .modifier(CardField(corners: corners))
            .frame(minWidth: 160)
        if settings.collectName {
            TextField("Name (optional)", text: $name, prompt: Text("Name (optional)"))
                .textContentType(.name)
                #if os(iOS)
                .submitLabel(.join)
                #endif
                .focused($focus, equals: .name)
                .onSubmit(signUp)
                .modifier(CardField(corners: corners))
                .frame(minWidth: 120)
        }
        CardButton(label: settings.design.buttonLabel, accent: accent, corners: corners, isBusy: isBusy, action: signUp)
    }

    private func submitEmail() {
        if settings.collectName { focus = .name } else { signUp() }
    }

    private func signUp() {
        guard !isBusy else { return }
        isBusy = true
        error = nil
        Task {
            defer { isBusy = false }
            do {
                try await subscription.subscribe(email: email, name: name)
                onSignUp()
            } catch {
                self.error = error.localizedDescription
                AccessibilityNotification.Announcement(error.localizedDescription).post()
                if error as? SignupCardsError == .invalidEmail { focus = .email }
            }
        }
    }
}
