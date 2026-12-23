import SwiftUI

/// Changes made in code to how cards look. Anything nil follows the dashboard.
struct CardStyle {
    var accent: Color?
    var corners: SignupCardCorners?
    var theme: SignupCardTheme?
    var showsBackground: Bool?
}

extension EnvironmentValues {
    @Entry var cardStyle = CardStyle()
}

extension View {
    /// Changes how signup cards inside this view look, in place of their dashboard design.
    ///
    /// ```swift
    /// SignupCard("YOUR_LIST")
    ///     .signupCardStyle(accent: .orange, corners: .pill)
    /// ```
    ///
    /// - Parameters:
    ///   - accent: The button's colour. Its text turns black or white to stay readable.
    ///   - corners: How rounded the card and its controls are.
    ///   - theme: Whether the card is light, dark, or matches the device.
    ///   - showsBackground: Use `false` in a `List` or `Form`, where the row already looks like a card.
    public func signupCardStyle(
        accent: Color? = nil,
        corners: SignupCardCorners? = nil,
        theme: SignupCardTheme? = nil,
        showsBackground: Bool? = nil
    ) -> some View {
        transformEnvironment(\.cardStyle) { style in
            style.accent = accent ?? style.accent
            style.corners = corners ?? style.corners
            style.theme = theme ?? style.theme
            style.showsBackground = showsBackground ?? style.showsBackground
        }
    }
}
