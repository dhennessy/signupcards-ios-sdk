import SwiftUI

/// The card's main button. Shows progress in place of its label while busy.
struct CardButton: View {
    let label: String
    let accent: Color
    let corners: SignupCardCorners
    let isBusy: Bool
    let action: () -> Void

    @Environment(\.self) private var environment

    var body: some View {
        Button(action: action) {
            Text(label)
                .bold()
                .foregroundStyle(accent.readableText(in: environment))
                .opacity(isBusy ? 0 : 1)
                .overlay {
                    if isBusy { ProgressView().controlSize(.small) }
                }
                #if os(iOS)
                .frame(maxWidth: .infinity)
                #endif
        }
        #if os(macOS)
        .buttonStyle(CardButtonStyle(accent: accent, corners: corners))
        #else
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(corners.buttonShape)
        .controlSize(.large)
        .tint(accent)
        #endif
        .allowsHitTesting(!isBusy)
        .accessibilityLabel(label)
    }
}
