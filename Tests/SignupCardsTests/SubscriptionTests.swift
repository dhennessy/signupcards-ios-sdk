import Foundation
import Testing
@testable import SignupCards

@MainActor
struct SubscriptionTests {
    let server = StubServer()
    let defaults = UserDefaults(suiteName: UUID().uuidString)!
    let signUp = "POST /v1/cards/key/subscriptions"
    let card = "GET /v1/cards/key?platform=\(CardServer.platform)"

    /// A new one each time, as if the app had been launched again.
    func launch() -> Subscription {
        Subscription(list: "key", server: server.cardServer, defaults: defaults)
    }

    func subscribed() async throws -> Subscription {
        server.answer(signUp, #"{"token":"t","status":"subscribed"}"#)
        let subscription = launch()
        try await subscription.subscribe(email: "a@example.com")
        return subscription
    }

    // MARK: Signing up

    @Test func signingUpIsRememberedAfterRelaunch() async throws {
        server.answer(signUp, #"{"token":"t","status":"unconfirmed"}"#)
        let subscription = launch()
        #expect(subscription.status == .notSubscribed)
        try await subscription.subscribe(email: " a@example.com\n", name: "  ")
        #expect(subscription.status == .unconfirmed)
        #expect(launch().status == .unconfirmed)
        #expect(server.calls == [.init(request: signUp, body: ["email": "a@example.com", "surface": CardServer.platform])])
    }

    @Test func theNameIsSentWhenGiven() async throws {
        server.answer(signUp, #"{"token":"t","status":"subscribed"}"#)
        try await launch().subscribe(email: "a@example.com", name: " Ann ")
        #expect(server.calls.first?.body?["name"] == "Ann")
    }

    @Test(arguments: [
        ("invalid_email", SignupCardsError.invalidEmail),
        ("list_not_found", .listNotFound),
        ("rate_limited", .tooManySignUps),
        ("brand_new_code", .server(message: "Details")),
    ])
    func failuresAreExplained(code: String, expected: SignupCardsError) async {
        server.answer(signUp, status: 400, #"{"error":{"code":"\#(code)","message":"Details"}}"#)
        let subscription = launch()
        await #expect(throws: expected) { try await subscription.subscribe(email: "a@example.com") }
        #expect(subscription.status == .notSubscribed)
    }

    @Test func obviousMistakesAreCaughtWithoutTheServer() async {
        await #expect(throws: SignupCardsError.invalidEmail) { try await launch().subscribe(email: "nope") }
        #expect(server.calls.isEmpty)
    }

    @Test func nonsenseFromTheServerIsAnError() async {
        server.answer(signUp, "<html>")
        await #expect(throws: SignupCardsError.server(message: ServerFailure.unknownMessage)) {
            try await launch().subscribe(email: "a@example.com")
        }
    }

    // MARK: Unsubscribing

    @Test func unsubscribingUsesTheTokenThenForgetsIt() async throws {
        let subscription = try await subscribed()
        server.answer("DELETE /v1/subscription", #"{"status":"unsubscribed"}"#)
        try await subscription.unsubscribe()
        #expect(server.calls.last?.token == "Bearer t")
        #expect(subscription.status == .notSubscribed)
        #expect(launch().status == .notSubscribed)
    }

    @Test func nobodyIsToldTheyHaveLeftIfItFailed() async throws {
        let subscription = try await subscribed()
        server.goOffline()
        await #expect(throws: SignupCardsError.offline) { try await subscription.unsubscribe() }
        #expect(subscription.status == .subscribed)
        #expect(launch().status == .subscribed)
    }

    @Test func unsubscribingWorksIfTheSubscriberWasDeleted() async throws {
        let subscription = try await subscribed()
        server.answer("DELETE /v1/subscription", status: 401, #"{"error":{"code":"invalid_token","message":""}}"#)
        try await subscription.unsubscribe()
        #expect(subscription.status == .notSubscribed)
    }

    // MARK: Changes made elsewhere

    @Test func refreshNoticesConfirmingAndUnsubscribingByEmail() async throws {
        server.answer(signUp, #"{"token":"t","status":"unconfirmed"}"#)
        let subscription = launch()
        try await subscription.subscribe(email: "a@example.com")
        server.answer("GET /v1/subscription", #"{"status":"subscribed"}"#)
        await subscription.refresh()
        #expect(subscription.status == .subscribed)
        server.answer("GET /v1/subscription", #"{"status":"unsubscribed"}"#)
        await subscription.refresh()
        #expect(subscription.status == .notSubscribed)
        #expect(launch().status == .notSubscribed)
    }

    @Test func refreshChangesNothingWhenOfflineOrNotSubscribed() async throws {
        await launch().refresh()
        #expect(server.calls.isEmpty)
        let subscription = try await subscribed()
        server.goOffline()
        await subscription.refresh()
        #expect(subscription.status == .subscribed)
    }

    // MARK: The card

    @Test func theLastCardIsKeptForWhenOffline() async {
        server.answer(card, #"{"design":{"headline":"Hello","theme":"dark"},"collectName":true,"privacyUrl":"https://example.com/p"}"#)
        let subscription = launch()
        #expect(subscription.settings == nil)
        await subscription.loadSettings()
        #expect(subscription.settings?.design.headline == "Hello")
        server.goOffline()
        let offline = launch()
        await offline.loadSettings()
        #expect(offline.settings?.design.theme == .dark)
        #expect(offline.settings?.collectName == true)
        #expect(offline.settings?.privacyUrl?.absoluteString == "https://example.com/p")
    }

    @Test func theBuiltInCardIsUsedIfNoneWasEverFetched() async {
        let subscription = launch()
        await subscription.loadSettings()
        #expect(subscription.settings == CardSettings())
    }

    @Test func cardsForTheSameListShareASubscription() {
        #expect(Subscription.list("same") === Subscription.list("same"))
        #expect(Subscription.list("same") !== Subscription.list("other"))
    }
}
