import SwiftUI

/// Gives text fields the card's corners.
struct CardField: ViewModifier {
    let corners: SignupCardCorners

    @ScaledMetric(relativeTo: .body) private var padding = 12.0

    func body(content: Content) -> some View {
        #if os(iOS)
        content
            .textFieldStyle(.plain)
            .padding(padding)
            .background(.background, in: .rect(cornerRadius: corners.controlRadius))
            .overlay { RoundedRectangle(cornerRadius: corners.controlRadius).strokeBorder(.tertiary) }
        #else
        content
            .textFieldStyle(.roundedBorder)
            .controlSize(.large)
        #endif
    }
}
