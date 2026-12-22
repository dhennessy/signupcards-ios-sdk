import SwiftUI

/// The card's surface and edge.
struct CardBackground: ViewModifier {
    let corners: SignupCardCorners
    let isShown: Bool

    func body(content: Content) -> some View {
        if isShown {
            content
                .padding()
                .background(.background.secondary, in: .rect(cornerRadius: corners.cardRadius))
                .overlay { RoundedRectangle(cornerRadius: corners.cardRadius).strokeBorder(.separator) }
        } else {
            content
        }
    }
}
