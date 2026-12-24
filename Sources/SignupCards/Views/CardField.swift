import SwiftUI

/// Gives text fields the card's corners.
struct CardField: ViewModifier {
    let corners: SignupCardCorners

    @ScaledMetric(relativeTo: .body) private var padding = 12.0

    func body(content: Content) -> some View {
        #if os(iOS)
        field(content)
            .textFieldStyle(.plain)
            .padding(padding)
            .background(.background, in: .rect(cornerRadius: corners.controlRadius))
            .overlay { RoundedRectangle(cornerRadius: corners.controlRadius).strokeBorder(.tertiary) }
        #else
        field(content)
            .textFieldStyle(.roundedBorder)
            .controlSize(.large)
        #endif
    }

    /// Undoes what a form does to its fields on the Mac: it shows each label beside the field,
    /// where it repeats the prompt, and aligns the text to the right. VoiceOver still reads the label.
    private func field(_ content: Content) -> some View {
        content
            .labelsHidden()
            .multilineTextAlignment(.leading)
    }
}
