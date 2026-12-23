import Foundation
import Observation

/// This device's subscription to a list.
///
/// ``SignupCard`` uses this for you. Use it directly to build your own interface,
/// such as a switch in your settings screen. Everything showing the same list
/// stays in step, because they all share one subscription.
///
/// ```swift
/// let subscription = Subscription.list("YOUR_LIST")
/// try await subscription.unsubscribe()
/// ```
@MainActor
@Observable
public final class Subscription {
    /// The live Signup Cards service.
    public nonisolated static let defaultServer = URL(string: "https://api.signup.cards")!

    public private(set) var status: SubscriptionStatus

    /// How to show the card, or nil until that is known.
    private(set) var settings: CardSettings?

    @ObservationIgnored private let list: String
    @ObservationIgnored private let server: CardServer
    @ObservationIgnored private let store: DeviceStore
    @ObservationIgnored private static var shared: [String: Subscription] = [:]

    init(list: String, server: CardServer, defaults: UserDefaults) {
        self.list = list
        self.server = server
        store = DeviceStore(list: list, defaults: defaults)
        status = store.subscription?.status ?? .notSubscribed
        settings = store.settings
    }

    /// The subscription to the list with this public key.
    /// - Parameters:
    ///   - key: Your list's public key.
    ///   - server: Only needed when testing against a different service.
    public static func list(_ key: String, server: URL = defaultServer) -> Subscription {
        let id = "\(server.absoluteString) \(key)"
        if let existing = shared[id] { return existing }
        let subscription = Subscription(list: key, server: CardServer(url: server, session: .shared), defaults: .standard)
        shared[id] = subscription
        return subscription
    }

    /// Signs someone up. Afterwards `status` is `.unconfirmed` if they need to follow
    /// a link in an email, and otherwise `.subscribed`.
    /// - Parameters:
    ///   - email: Spaces around it are ignored.
    ///   - name: Ignored unless the list asks for names.
    public func subscribe(email: String, name: String? = nil) async throws {
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard email.contains("@") else { throw SignupCardsError.invalidEmail }
        save(try await server.subscribe(list: list, email: email, name: name?.isEmpty == false ? name : nil))
    }

    /// Unsubscribes this person. It takes effect immediately.
    ///
    /// If they had already signed up on another device, they are sent an email to
    /// finish. For privacy you are not told, so always mention it.
    public func unsubscribe() async throws {
        guard let token = store.subscription?.token else { return }
        do {
            try await server.unsubscribe(token: token)
        } catch is UnknownTokenError {
            // The subscriber was deleted, so they have already left.
        }
        save(nil)
    }

    /// Checks with the server, in case someone confirmed or unsubscribed by email.
    /// If the server cannot be reached, nothing changes.
    public func refresh() async {
        guard let token = store.subscription?.token else { return }
        do {
            let latest = try await server.status(token: token)
            // They may have signed up or unsubscribed here while this was loading.
            guard store.subscription?.token == token else { return }
            save(latest == .notSubscribed ? nil : SavedSubscription(token: token, status: latest))
        } catch is UnknownTokenError {
            if store.subscription?.token == token { save(nil) }
        } catch {}
    }

    /// Fetches the latest card. If that fails, the last one is kept, or the built-in design used.
    func loadSettings() async {
        do {
            let latest = try await server.settings(list: list)
            if latest != settings { settings = latest }
            store.settings = latest
        } catch is CancellationError {
            // The card has gone, so leave it to try again next time.
        } catch {
            if settings == nil { settings = CardSettings() }
        }
    }

    private func save(_ subscription: SavedSubscription?) {
        store.subscription = subscription
        status = subscription?.status ?? .notSubscribed
    }
}
