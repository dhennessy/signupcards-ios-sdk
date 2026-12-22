/// A card's text and appearance, as set in the dashboard.
struct CardDesign: Equatable, Sendable {
    var headline = "Stay in the loop"
    var details = "Get occasional news and updates by email."
    var buttonLabel = "Sign up"
    var successMessage = "Thanks for signing up."
    /// Six-digit hex, such as #2563eb.
    var accentColor = "#2563eb"
    var theme = SignupCardTheme.auto
    var corners = SignupCardCorners.rounded
}

extension CardDesign: Codable {
    enum CodingKeys: String, CodingKey {
        case headline, buttonLabel, successMessage, accentColor, theme, corners
        case details = "description"
    }

    /// Released apps live for years, so anything missing or unrecognised falls back to the default.
    init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        func read<Value: Decodable>(_ key: CodingKeys, into value: inout Value) {
            if let found = try? values.decode(Value.self, forKey: key) { value = found }
        }
        self.init()
        read(.headline, into: &headline)
        read(.details, into: &details)
        read(.buttonLabel, into: &buttonLabel)
        read(.successMessage, into: &successMessage)
        read(.accentColor, into: &accentColor)
        read(.theme, into: &theme)
        read(.corners, into: &corners)
    }
}
