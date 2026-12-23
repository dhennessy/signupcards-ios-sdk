import SwiftUI

/// A card that lets people join your mailing list, and leave it again.
///
/// Put it anywhere in your app, using your list's public key:
///
/// ```swift
/// SignupCard("YOUR_LIST")
/// ```
///
/// Its text and appearance come from your dashboard, so you can change them
/// without releasing an update. To change the look in one place, use
/// ``SwiftUICore/View/signupCardStyle(accent:corners:theme:showsBackground:)``.
public struct SignupCard: View {
    private let subscription: Subscription

    /// - Parameters:
    ///   - list: Your list's public key.
    ///   - server: Only needed when testing against a different service.
    public init(_ list: String, server: URL = Subscription.defaultServer) {
        subscription = .list(list, server: server)
    }

    init(subscription: Subscription) {
        self.subscription = subscription
    }

    /// Something that has just happened, which changes the wording.
    private enum Event { case signedUp, unsubscribed }

    @State private var event: Event?
    @AccessibilityFocusState private var isTitleFocused: Bool
    @Environment(\.cardStyle) private var style
    @Environment(\.colorScheme) private var colorScheme

    private var settings: CardSettings { subscription.settings ?? CardSettings() }
    private var design: CardDesign { settings.design }
    private var corners: SignupCardCorners { style.corners ?? design.corners }
    private var accent: Color { style.accent ?? Color(hex: design.accentColor) ?? .accentColor }

    private var cardColorScheme: ColorScheme {
        switch style.theme ?? design.theme {
        case .auto: colorScheme
        case .light: .light
        case .dark: .dark
        }
    }

    public var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3)
                    .bold()
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($isTitleFocused)
                Text(details)
                    .foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)

            if subscription.status != .notSubscribed {
                UnsubscribeButton(subscription: subscription) { show(.unsubscribed) }
            } else if event == .unsubscribed {
                CardLink(label: "Sign up again") { event = nil }
            } else {
                CardForm(subscription: subscription, settings: settings, accent: accent, corners: corners) { show(.signedUp) }
                    .padding(.top, 8)
            }

            if settings.badge == true {
                CardFootnote(label: "Powered by Signup Cards", destination: Self.website)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: 440, alignment: .leading)
        .modifier(CardBackground(corners: corners, isShown: style.showsBackground ?? true))
        .environment(\.colorScheme, cardColorScheme)
        .redacted(reason: subscription.settings == nil ? .placeholder : [])
        .disabled(subscription.settings == nil)
        .task(update)
    }

    /// Loads the card, then again whenever people come back to the app, perhaps from confirming in their email.
    @Sendable private func update() async {
        await load()
        // Unlike `scenePhase`, this also works in apps that use UIKit or AppKit.
        for await _ in NotificationCenter.default.notifications(named: Self.didBecomeActive).map({ _ in }) {
            await load()
        }
    }

    private func load() async {
        async let settings: Void = subscription.loadSettings()
        async let status: Void = subscription.refresh()
        _ = await (settings, status)
    }

    #if os(macOS)
    private static let didBecomeActive = NSApplication.didBecomeActiveNotification
    #else
    private static let didBecomeActive = UIApplication.didBecomeActiveNotification
    #endif

    private static let website = URL(string: "https://signup.cards/")!

    private var title: String {
        switch subscription.status {
        case .unconfirmed: "Check your email"
        case .subscribed: event == .signedUp ? design.successMessage : "You’re subscribed"
        case .notSubscribed: event == .unsubscribed ? "You’re unsubscribed" : design.headline
        }
    }

    private var details: String {
        switch subscription.status {
        case .unconfirmed: "Follow the link we sent you to confirm your subscription."
        case .subscribed: "You can unsubscribe here at any time."
        // Always shown, because saying it only when it applies would reveal who is on the list.
        case .notSubscribed: event == .unsubscribed ? "If you signed up before on another device, check your email to finish." : design.details
        }
    }

    private func show(_ event: Event) {
        self.event = event
        // The control that had focus has gone, so VoiceOver moves to the new title.
        isTitleFocused = true
    }
}

#Preview("Card") {
    SignupCard("preview")
        .padding()
}

#Preview("Styled") {
    SignupCard("preview")
        .signupCardStyle(accent: .yellow, corners: .pill, theme: .dark)
        .padding()
}
