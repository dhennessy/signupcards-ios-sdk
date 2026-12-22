/// Whether the person using this device is on a list.
public enum SubscriptionStatus: String, Codable, Sendable {
    /// Not on the list, or has unsubscribed.
    case notSubscribed = "unsubscribed"
    /// Signed up, but has not followed the link in the confirmation email yet.
    case unconfirmed
    case subscribed
}
