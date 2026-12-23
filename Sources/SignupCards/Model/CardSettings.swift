import Foundation

/// Everything the server says about how to show a list's card.
struct CardSettings: Codable, Equatable, Sendable {
    var design = CardDesign()
    /// Whether the card also asks for a name.
    var collectName = false
    var privacyUrl: URL?
    /// Whether to say "Powered by Signup Cards". Optional, because cards saved by earlier versions do not have it.
    var badge: Bool?
}
