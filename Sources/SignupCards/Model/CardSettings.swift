import Foundation

/// Everything the server says about how to show a list's card.
struct CardSettings: Codable, Equatable, Sendable {
    var design = CardDesign()
    /// Whether the card also asks for a name.
    var collectName = false
    var privacyUrl: URL?
}
