#if os(macOS)
import SwiftUI

/// Fills the button with the card's own colour on the Mac.
///
/// The system's prominent style loses its colour when the window is not in front,
/// which would leave white text on a white button.
struct CardButtonStyle: ButtonStyle {
    let accent: Color
    let corners: SignupCardCorners

    private var shape: AnyShape {
        corners == .pill ? AnyShape(.capsule) : AnyShape(.rect(cornerRadius: min(corners.controlRadius, 7)))
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(accent, in: shape)
            .overlay {
                shape.fill(.black.opacity(configuration.isPressed ? 0.15 : 0))
            }
            .contentShape(.rect)
    }
}
#endif
