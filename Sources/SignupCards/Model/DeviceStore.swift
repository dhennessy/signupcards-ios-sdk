import Foundation

/// Remembers a list's subscription and card between launches.
///
/// This uses user defaults rather than the keychain. The token can only
/// unsubscribe one person from one list, and the keychain would show password
/// prompts in Mac apps that are not sandboxed, and outlive the app on iOS.
struct DeviceStore {
    let list: String
    let defaults: UserDefaults

    var subscription: SavedSubscription? {
        get { read("subscription") }
        nonmutating set { write(newValue, "subscription") }
    }

    /// The last card fetched, shown while the latest one loads or when offline.
    var settings: CardSettings? {
        get { read("card") }
        nonmutating set { write(newValue, "card") }
    }

    private func key(_ name: String) -> String {
        "SignupCards.\(name).\(list)"
    }

    private func read<Value: Decodable>(_ name: String) -> Value? {
        defaults.data(forKey: key(name)).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }

    private func write(_ value: (some Encodable)?, _ name: String) {
        defaults.set(value.flatMap { try? JSONEncoder().encode($0) }, forKey: key(name))
    }
}
