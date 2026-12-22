/// What this device remembers after someone signs up.
struct SavedSubscription: Codable, Equatable, Sendable {
    /// Lets this device check the subscription and unsubscribe, and nothing else.
    var token: String
    var status: SubscriptionStatus
}
